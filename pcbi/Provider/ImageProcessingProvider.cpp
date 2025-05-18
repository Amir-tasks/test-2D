#include "ImageProcessingProvider.h"
#include <opencv2/opencv.hpp>
#include <QFile>
#include <iostream>

#define BACKGROUND_HISTOGRAM_8Bit ":/Images/BgHistogram8.png"
#define BACKGROUND_HISTOGRAM_16Bit ":/Images/BgHistogram16.png"

cv::Mat loadFromQrc(QString qrc, int flag = cv::IMREAD_UNCHANGED)
{
    qDebug() << "loadFromQrc";
    QFile file(qrc);
    cv::Mat m;
    if(file.open(QIODevice::ReadOnly))
    {
        qint64 sz = file.size();
        
        std::vector<uchar> buf(sz);
        file.read((char*)buf.data(), sz);
        m = cv::imdecode(buf, flag);
    }
    return m;
}

ImageProcessingProvider::ImageProcessingProvider(const std::string &rootProject, const std::string &originalExtension, const std::string &thumbnailExtension):
    QQuickImageProvider(QQmlImageProviderBase::Image), fileHelper(rootProject, originalExtension, thumbnailExtension)
  
{
    auto armanclass = std::make_unique<ArmanClass>() ;
    this -> bitDepth = armanclass->getBitDepth() ;
    this -> bgCvHisto = getbgCvHisto(8/*this -> bitDepth*/).clone();
}

cv::Mat ImageProcessingProvider::getbgCvHisto(uint8_t bitDepth)
{
    return (bitDepth == 8) ? loadFromQrc(BACKGROUND_HISTOGRAM_8Bit) : loadFromQrc(BACKGROUND_HISTOGRAM_16Bit);
}

void ImageProcessingProvider::Log(std::string s)
{
#if defined DEBUG_IMAGEPROCESSING || defined DEBUG
    std::cout << "LOG:  " << s.c_str() << std::endl;
#endif
}

QImage ImageProcessingProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize)
{
    qDebug() << "ImageProcessingProvider requestImage";
    
    // first update qImage and qHisto
    updateQtImages();
    
    QString s = id.split("/")[0];
    
    if(s == "image")
    {
        Log("get currentStep.qImage");
        return this->currentStep.qImage;
    }
    else if(s == "temp-image")
    {
        Log("get tempStep.qImage");
        return this->tempStep.qImage;
    }
    else if(s == "histo")
    {
        Log("get currentStep.qHisto");
        return this->currentStep.qHisto;
    }
    else if(s == "temp-histo")
    {
        Log("get tempStep.qHisto");
        return this->tempStep.qHisto;
    }
    else
    {
        Log("get else image");
        return this->currentStep.qImage;
    }
}
void ImageProcessingProvider::setContrast(int val)
{
    int maxVal = (this -> bitDepth == 16) ? 65535 : 255 ;
    if(val < 0 || val > maxVal)
        return;
    
    // if val == 0 we set the temp image to current step
    if(val == 0)
    {
        this->tempStep.image = this->currentStep.image.clone();
        emit signalProcessImage();
        return;
    }
    
    // adjust contrast and put it to the `tempStep`
    imageprocessing::adjust_contrast(this->currentStep.image, this->tempStep.image, val);
    emit signalProcessImage();
}

void ImageProcessingProvider::setMedian(int val)
{
    if(val < 1 || val > 9)
        return;
    
    int m = 2 * val - 1;
    
    if(val == 1)
    {
        this->tempStep.image = this->currentStep.image.clone();
        emit signalProcessImage();
        return;
    }
    
    Log("Levele:" + std::to_string(val));
    // adjust median and put it to the `tempStep`
    cv::medianBlur(this->currentStep.image, this->tempStep.image, m);
    emit signalProcessImage();
}

void ImageProcessingProvider::setBrightness(int val)
{
    // validate the input
    int maxVal = (this -> bitDepth == 16) ? 65535 : 255 ;
    if(val < 0 || val > maxVal)
        return;
    
    // if val == 0 we set the temp image to current step
    if(val == 0)
    {
        this->tempStep.image = this->currentStep.image.clone();
        emit signalProcessImage();
        return;
    }
    
    // adjust brightness and put it to the `tempStep`
    imageprocessing::adjust_brightness(this->currentStep.image, this->tempStep.image, val);
    
    emit signalProcessImage();
}

void ImageProcessingProvider::setSharpness(int amount, int radius)
{
    // validate the input
    if(amount < 0 || amount > 20)
        return;
    
    if(radius < 0 || radius > 50)
        return;
    
    // if val == 0 we set the temp image to current step
    if(amount == 0 && radius == 0)
    {
        this->tempStep.image = this->currentStep.image.clone();
        emit signalProcessImage();
        return;
    }
    
    imageprocessing::adjust_sharpenning(this->currentStep.image, this->tempStep.image, amount / 10, radius);
    
    // adjust brightness and put it to the `tempStep`
    emit signalProcessImage();
}

// Ha
QString ImageProcessingProvider::stitcher(QVariantList fileNames ,int projectId, int cols, int rows, int pattern, int padding)
{
    std::vector<std::string> imagesPath ;
    foreach(QVariant name , fileNames)
    {
        if(!fileHelper.isOriginalImageExists(projectId , name.toString().toStdString()))
            return "";
        
        std::string imagePath = fileHelper.getOrgProjectImagePath(projectId, name.toString().toStdString());
        imagesPath.push_back(imagePath) ;
    }
    
    // passing parameter to stitch function
    cv::Mat output_image ;
    imageprocessing::Stitch(imagesPath , output_image , cols , rows , pattern , padding) ;
    
    // save the stitched image in imagePath
    // define a unique filename for captured image using datetime
    std::time_t t = std::time(0);
    std::tm *now = std::localtime(&t);
    auto filename =  fmt::format("{}{:02d}{:02d}-{:02d}{:02d}{:02d}{:02d}", now->tm_year + 1900, now->tm_mon + 1, now->tm_mday,now->tm_hour, now->tm_min, now->tm_sec , now->tm_sec/1000);
    
    cv::imwrite(fileHelper.getOrgProjectImagePath(projectId,filename) , output_image) ;
    cv::imwrite(fileHelper.getThumbProjectImagePath(projectId,filename) , output_image) ;
    
    return filename.c_str();
    
}

void ImageProcessingProvider::showFoto(int projectId)
{
    QString program = "/usr/bin/showfoto";
    QStringList arguments;
    QString arg = QString::fromStdString(fileHelper.getRootProject())+ QString::number(projectId) + "/org";
    arguments.append(arg)   ;
    
    QProcess *myProcess = new QProcess(this);
    myProcess->start(program, arguments);
    qDebug()<<myProcess->errorString();
}

void ImageProcessingProvider::removeFishEyesDistortion()
{
    std::string images_path = this ->rootProjectPath+ std::string("fishEyes/*") + ORIGINAL_EXTENSION;
    try{
        imageprocessing::remove_fisheyes_distortion(images_path , this -> blackSquersAxisX ,this -> blackSquersAxisY, this ->k , this ->mtx ) ;
        DatabaseHandler *databaseHandler = new DatabaseHandler();
        int errorcode=databaseHandler->updateSphericalmatVisibleCalibration(this ->mtx.at<double>(0,0),this ->mtx.at<double>(0,1),this ->mtx.at<double>(0,2),this ->mtx.at<double>(1,0),this ->mtx.at<double>(1,1),this ->mtx.at<double>(1,2),this ->mtx.at<double>(2,0),this ->mtx.at<double>(2,1),this ->mtx.at<double>(2,2),1);
        if(errorcode)
            emit runtimeError("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۸)");
        
        databaseHandler->updateDistortioncoefVisibleCalibration(this ->k.at<double>(0,0),this ->k.at<double>(0,1),this ->k.at<double>(0,2),this ->k.at<double>(0,3) ,0,1);
        
        emit signalDoneRemoveFishEyesDistortion(
                    /*fx*/ this ->mtx.at<double>(0,0) ,
                    /*c1r2*/ this ->mtx.at<double>(0,1) ,
                    /*cx*/ this ->mtx.at<double>(0,2) ,
                    /*c2r1*/ this ->mtx.at<double>(1,0),
                    /*fy*/ this ->mtx.at<double>(1,1),
                    /*cy*/ this ->mtx.at<double>(1,2),
                    /*c3r1*/ this ->mtx.at<double>(2,0),
                    /*c3r2*/ this ->mtx.at<double>(2,1),
                    /*c3r3*/ this ->mtx.at<double>(2,2) ,
                    /*k1*/ this ->k.at<double>(0,0) ,
                    /*k2*/ this ->k.at<double>(0,1),
                    /*k3*/ this ->k.at<double>(0,2),
                    /*p1*/ this ->k.at<double>(0,3)) ;
        delete databaseHandler;
        
    } catch (std::exception &ex) {
        std::cout << "Generic exception from std :" << std::endl;
        std::cout << ex.what() << std::endl;
        emit signalFaltRemoveFishEyesDistortion() ;
    }
}
int ImageProcessingProvider::getMaxCurrentIndex()
{
    return maxCurrentIndex;
}

void ImageProcessingProvider::seCurrentIndex(int Index)
{
    currentIndex = Index ;
}

int ImageProcessingProvider::getCurrentIndex()
{
    return currentIndex;
}

void ImageProcessingProvider::setLevel(int minValue, float gamma, int maxValue, int bitDepth)
{
    int max_value = 255 ;
    if (bitDepth == 8) {
        max_value = 255 ;
    }
    Log("Set levele: min value:" +
        std::to_string(minValue) +
        ", gamma:" + std::to_string(gamma) +
        ", maxValue:" + std::to_string(maxValue));
    
    // if val == 0 we set the temp image to current step
    if(minValue == 0 && (int)gamma == 1 && maxValue == max_value)
    {
        this->tempStep.image = this->currentStep.image.clone();
        emit signalProcessImage();
        return;
    }
    
    imageprocessing::adjust_level(this->currentStep.image, this->tempStep.image, minValue, maxValue, gamma, true, bitDepth);
    
    emit signalProcessImage();
}

void ImageProcessingProvider::invert(bool val)
{
    this->ShowInvert = val;

    imageprocessing::Invert(this->currentStep.image , this->tempStep.image);

    emit signalProcessImage();
    
}

void ImageProcessingProvider::setColormap(int val)
{
    if(val < 1 || val > 21)
    {
        return;
    }
    
    imageprocessing::adjust_colormap(this->currentStep.image, this->tempStep.image, val-1);
    
    emit signalProcessImage();
}

void ImageProcessingProvider::addText(QString text, int x, int y, int fontSize, QString fontColor)
{
    imageprocessing::adjust_text(this->currentStep.image, this->tempStep.image, text.toStdString(), x, y, fontSize, fontColor.toStdString());
    emit signalProcessImage();
}

void ImageProcessingProvider::addRectangle( int x, int y, int width, int height)
{
    imageprocessing::draw_rectangle(this->currentStep.image, this->tempStep.image, x, y, width, height);
    emit signalProcessImage();
}

void ImageProcessingProvider::addCircle(int x, int y, int width, int height)
{
    imageprocessing::draw_circle(this->currentStep.image, this->tempStep.image,  x, y, width, height);
    emit signalProcessImage();
}

void ImageProcessingProvider::addLine(int startx, int starty, int endx, int endy)
{
    imageprocessing::draw_line(this->currentStep.image, this->tempStep.image, startx, starty, endx, endy);
    emit signalProcessImage();
}

void ImageProcessingProvider::setShowEdge(bool show)
{
    this->ShowEdge = show;

    imageprocessing::show_edge(this->currentStep.image  , this->tempStep.image) ;

    emit signalProcessImage();
}

void ImageProcessingProvider::loadImage(int projectId, QString filename)
{
    // clear the past steps
    clearSteps();
    
    Log("Load image");
    
    // declare `imagePath` based  on `RootProject` and `OriginalExtension` property
    auto imagePath = fileHelper.getOrgProjectImagePath(projectId, filename.toStdString());
    
    // read image and fill the temp file because we want  add to `steps` vector in next instruct
    this->tempStep = Step{};
    this->tempStep.image = cv::imread(imagePath, cv::IMREAD_UNCHANGED);
    if (this->tempStep.image.depth() == 2) {
        // convert 16 bit image to 8 bit image
        // because for using post procceing , we need 8 bit-depth images .
        cv::convertScaleAbs(this->tempStep.image,this->tempStep.image,255.0 / 65535.0) ;
    }
    
    // hold the details of image
    this->ProjectId = projectId;
    this->Filename = filename;
    
    // add out first step when we want to load an image and show popup
    addStep();
}

bool ImageProcessingProvider::saveImage()
{
    // get the image and thumb pathes to store the edited image on them
    auto imagePath = fileHelper.getOrgProjectImagePath(this->ProjectId, this->Filename.toStdString());
    auto thumbPath = fileHelper.getThumbProjectImagePath(this->ProjectId, this->Filename.toStdString());
    
    cv::imwrite(imagePath.c_str(), this->currentStep.image);
    cv::imwrite(thumbPath.c_str(), this->currentStep.image);
    
    Log("IMAGEPATH:" + imagePath);
    Log("thumbPath:" + thumbPath);
    
    
    // clear the past steps
    clearSteps();
    return true;
}

int ImageProcessingProvider::getTempChannels()
{
    return this->tempStep.image.channels();
}


bool ImageProcessingProvider::firstStep()
{
    // if we are on the first element of list, we don't need do anything
    if(currentStepIndex == 0){
        return false;
    }
    
    if(currentStepIndex > 0)
    {
        // update the current step to first index
        currentStepIndex = 0;
        currentStep = steps.at(0);
        
        emit signalUpdateStep();
        
        return true;
    }
    
    return false;
}

bool ImageProcessingProvider::previousStep()
{
    // if we are on the first element of list, we do'nt need do anything
    if(currentStepIndex == 0){
        return false;
    }
    
    if (currentStepIndex > 0)
    {
        // update the current step and its index
        currentStepIndex --;
        currentStep = steps.at(currentStepIndex);
        
        
        emit signalUpdateStep();
        
        return true;
    }
    
    return false;
}

bool ImageProcessingProvider::nextStep()
{
    // if we  are on the head of list, we  don't need do anything
    if(currentStepIndex == steps.size() - 1)
        return false;
    
    if(currentStepIndex < steps.size() - 1)
    {
        // update the current step and its index
        currentStepIndex++;
        currentStep = steps.at(currentStepIndex);
        
        emit signalUpdateStep();
        
        return true;
    }
    
    return false;
}

void ImageProcessingProvider::addStep()
{
    /*
     * add step is a critical function that we have
     * first of all you shoud notice that the reference of current step and temp step of images must be difference
     * because in image processing function like `setContrast, setBrightness ,...` we use temp image as the output of function
     * and if the references are the same, we have corrupted the files
     */
    // if our steps is empty
    if(currentStepIndex == INDEX_NONE)
    {
        // calculate histogram and fill the new step
        imageprocessing::calculate_histogram(this->bgCvHisto, this->tempStep.image, this->tempStep.histo , this -> bitDepth);
        
        steps = std::vector<Step>();
        
        // create a new step that we want to add to list
        auto newStep = Step{this->tempStep.image.clone(), this->tempStep.histo.clone()};
        steps.push_back(newStep);
        
        // update the current step
        this->currentStep = newStep;
        this->currentStepIndex = 0;
        
        emit signalUpdateStep();
    }
    // if we are on the last step(i.e we didn't undo changes)
    else if (currentStepIndex == steps.size() - 1)
    {
        // calculate histogram and fill the new step
        imageprocessing::calculate_histogram(this->bgCvHisto, this->tempStep.image, this->tempStep.histo, this -> bitDepth);
        
        // create a new step that we want to add to list
        auto newStep = Step{this->tempStep.image.clone(), this->tempStep.histo.clone()};
        steps.push_back(newStep);
        
        // update the current step
        this->currentStep = newStep;
        this->currentStepIndex = steps.size() - 1;
        
        emit signalUpdateStep();
    }
    else
    {
        // first remove the next steps from the vector and then add the new step
        while(currentStepIndex != steps.size() - 1)
            steps.pop_back();
        
        // calculate histogram and fill the new step
        imageprocessing::calculate_histogram(this->bgCvHisto, this->tempStep.image, this->tempStep.histo, this -> bitDepth);
        
        // create a new step that we want to add to list
        auto newStep = Step{this->tempStep.image.clone(), this->tempStep.histo.clone()};
        steps.push_back(newStep);
        
        // update the current step
        this->currentStep = newStep;
        this->currentStepIndex = steps.size() - 1;
        
        emit signalUpdateStep();
    }
}


void ImageProcessingProvider::clearSteps()
{
    if (currentStepIndex == INDEX_NONE)
        return;
    
    // remove all of steps in vector
    steps.erase(steps.begin(), steps.end());
    currentStepIndex = INDEX_NONE;
}


void ImageProcessingProvider::slotUpdateImage(const QImage &image, const QImage &histo)
{
    
}

void ImageProcessingProvider::footerImageSlot(const QString& dsetinationFilePath , const QString &srcFile, const int &voltage, const int &current, const int &gain,
                                              const int &exposerTime, const QString &label,const QVariantList &serials)
{
    // -1 flag mean : this value, the loaded image is returned as it is
    cv::Mat input_frame = cv::imread(srcFile.toStdString() , cv::IMREAD_UNCHANGED) ;
    if (input_frame.empty()) {
        return;
    }
    cv::Mat output_frame ;
    
    if(getIsVoltageInFooter()){
        setVoltage(voltage) ;
    }
    else {
        setVoltage(0) ;
    }
    
    if(getIsCurrentInFooter()) {
        setCurrent(current) ;
    }
    else {
        setCurrent(0) ;
    }
    if(getIsGainInFooter()) {
        setGain(gain) ;
    }
    else {
        setGain(0) ;
    }
    if(getIsExpuserInFooter()) {
        setExpuser(exposerTime) ;
    }
    else {
        setExpuser(0) ;
    }
    if(getIsLabelInFooter()) {
        setLabel(label.toStdString()) ;
    }
    else {
        setLabel("") ;
    }

    QStringList pices = srcFile.split("/") ;
    QString fileNameWithType= pices.value(7) ;
    QStringList datePices = fileNameWithType.split(".") ;
    std::string date= datePices.value(0).toStdString() ;
    //    int n=serials.length();
    std::string list[labelrows][labelcols];
    Json::Reader reader;
    Json::Value root;

    foreach(QVariant serial,serials){
        reader.parse((serial.toString()).toStdString(), root, true);
        list[root["Row"].asInt()][root["Col"].asInt()]=root["Serial"].asString();
    }

    imageprocessing::add_footer(input_frame , output_frame , 10 , "#ffffff" , getVoltage() , getCurrent() , getGain() , getExpuser() , getLabel() ,date,list) ;
    cv::imwrite(dsetinationFilePath.toStdString() , output_frame) ;
    
}


void ImageProcessingProvider::updateQtImages()
{
    // we need call copy function to create a copy of main image (becasuse of  memory reference)

    this->currentStep.qImage = QImage((const uchar*)this->currentStep.image.data,
                                       this->currentStep.image.cols,
                                       this->currentStep.image.rows,
                                       this->currentStep.image.step,
                                       (this->currentStep.image.depth() == 2) ? QImage::Format::Format_Grayscale16 :
                                       ((this->currentStep.image.channels() == 3) ? QImage::Format::Format_BGR888 :
                                       QImage::Format::Format_Grayscale8)).copy();

    
    this->currentStep.qHisto = QImage((const uchar*)this->currentStep.histo.data,
                                      this->currentStep.histo.cols,
                                      this->currentStep.histo.rows,
                                      this->currentStep.histo.step,
                                      QImage::Format::Format_BGR888).copy();
    

    this->tempStep.qImage = QImage((const uchar*)this->tempStep.image.data,
                                    this->tempStep.image.cols,
                                    this->tempStep.image.rows,
                                    this->tempStep.image.step,
                                    (this->tempStep.image.depth() == 2) ? QImage::Format::Format_Grayscale16 :
                                    ((this->tempStep.image.channels() == 3) ? QImage::Format::Format_BGR888 :
                                    QImage::Format::Format_Grayscale8)).copy();
    
    
    this->tempStep.qHisto = QImage((const uchar*)this->tempStep.histo.data,
                                   this->tempStep.histo.cols,
                                   this->tempStep.histo.rows,
                                   this->tempStep.histo.step,
                                   QImage::Format::Format_BGR888).copy();
    
    // check if the shoe edge flag is on, process image to show edges
    if(this->ShowEdge)
    {
        this->currentStep.image = this->tempStep.image ;
    }
    
    if(this->ShowInvert)
    {
        this->currentStep.image = this->tempStep.image ;
    }  
}

int ImageProcessingProvider::getExpuser() const
{
    return expuser;
}

void ImageProcessingProvider::setExpuser(int newExpuser)
{
    expuser = newExpuser;
}

std::string ImageProcessingProvider::getLabel() const
{
    return label;
}

void ImageProcessingProvider::setLabel(std::string newLabel)
{
    label = newLabel;
}

int ImageProcessingProvider::getGain() const
{
    return gain;
}

void ImageProcessingProvider::setGain(int newGain)
{
    gain = newGain;
}

int ImageProcessingProvider::getCurrent() const
{
    return current;
}

void ImageProcessingProvider::setCurrent(int newCurrent)
{
    current = newCurrent;
}

int ImageProcessingProvider::getVoltage() const
{
    return voltage;
}

void ImageProcessingProvider::setVoltage(int newVoltage)
{
    voltage = newVoltage;
}

bool ImageProcessingProvider::getIsExpuserInFooter() const
{
    return isExpuserInFooter;
}

void ImageProcessingProvider::setIsExpuserInFooter(bool newIsExpuserInFooter)
{
    isExpuserInFooter = newIsExpuserInFooter;
}

bool ImageProcessingProvider::getIsGainInFooter() const
{
    return isGainInFooter;
}

void ImageProcessingProvider::setIsGainInFooter(bool newIsGainInFooter)
{
    isGainInFooter = newIsGainInFooter;
}

void ImageProcessingProvider::setIsLabelInFooter(bool newIsLabelInFooter)
{
    isLabelInFooter = newIsLabelInFooter;
}

bool ImageProcessingProvider::getIsCurrentInFooter() const
{
    return isCurrentInFooter;
}

void ImageProcessingProvider::setIsCurrentInFooter(bool newIsCurrentInFooter)
{
    isCurrentInFooter = newIsCurrentInFooter;
}

bool ImageProcessingProvider::getIsVoltageInFooter() const
{
    return isVoltageInFooter;
}

bool ImageProcessingProvider::getIsLabelInFooter() const
{
    return isLabelInFooter;
}
void ImageProcessingProvider::setIsVoltageInFooter(bool newIsVoltageInFooter)
{
    isVoltageInFooter = newIsVoltageInFooter;
}
const cv::Mat &ImageProcessingProvider::getMtx() const
{
    return mtx;
}

const cv::Mat &ImageProcessingProvider::getK() const
{
    return k;
}


void ImageProcessingProvider::setBlackSquersAxisY(int newBlackSquersAxisY)
{
    blackSquersAxisY = newBlackSquersAxisY;
}

void ImageProcessingProvider::setBlackSquersAxisX(int newBlackSquersAxisX)
{
    blackSquersAxisX = newBlackSquersAxisX;
}
