#include "DetectorThread.h"
#include <unistd.h>
#include <chrono>
#include <thread>
#include <fmt/core.h>


///

void Log(std::string s)
{
#if defined DEBUG_DETECTOR || defined DEBUG
    std::cout << "Detector thread LOG:  " << s.c_str() << std::endl;
#endif
}

QImage convertCvImageToQImage(cv::Mat &mat, QImage::Format format) {
    return QImage(mat.data, mat.cols, mat.rows, mat.step, format);
}

std::vector<cv::Mat> loadImages(std::string path , std::vector<cv::Mat> cvImages , int count) {
    for (int i = 0 ; i < count ; i++) {
        cv::Mat openCvImage ;
        openCvImage = cv::imread(path + std::to_string(i) + ".tiff", cv::IMREAD_UNCHANGED) ;
        cvImages.push_back(openCvImage) ;

        system(fmt::format("rm -f {}" , path + std::to_string(i) + ".tiff").c_str());
    }
    return cvImages;
}

// this config runs once
void config_camera(GenApi::INodeMap &nodeMap , int binning)
{
    Pylon::CEnumParameter(nodeMap, "PixelFormat").SetValue("Mono12");
    Pylon::CIntegerParameter(nodeMap, "BinningHorizontal").SetValue(binning);
    Pylon::CIntegerParameter(nodeMap, "BinningVertical").SetValue(binning);
    Pylon::CEnumParameter(nodeMap, "BinningVerticalMode").SetValue("Sum");

    auto pixelType = Pylon::CEnumParameter(nodeMap, "PixelFormat").GetValue();
    auto binningHorizontal = Pylon::CIntegerParameter(nodeMap, "BinningHorizontal").GetValue();
    auto binningVertical = Pylon::CIntegerParameter(nodeMap, "BinningVertical").GetValue();
    auto binningVerticalMode = Pylon::CEnumParameter(nodeMap, "BinningVerticalMode").GetValue();

    Log("pixel type: " + std::string(pixelType));
    Log("binning Horizontal: " + std::to_string(binningHorizontal));
    Log("binning Vertical: " + std::to_string(binningVertical));
    Log("binning Vertical Mode: " + std::string(binningVerticalMode));
}

// this config runs periodically
void DetectorThread::config_camera_p(GenApi_3_1_Basler_pylon::INodeMap &nodeMap, float exposure, float gain)
{
    if (this -> detectorType) {
        Log("ExposureMode");
        Pylon::CFloatParameter(nodeMap, "ExposureTimeAbs").SetValue(exposure);
        Log("GainSelector");
        Pylon::CIntegerParameter(nodeMap, "GainRaw").SetValue(gain*49);
    }
    else {
        Pylon::CFloatParameter(nodeMap, "ExposureTime").SetValue(exposure);
        Pylon::CFloatParameter(nodeMap, "Gain").SetValue(gain);
    }
}

void DetectorThread::setKByDistortionCoefCalibrationStruct(std::shared_ptr<DistortionCoefCalibration> distCoefCal )
{
    this->k[0][0] = distCoefCal->K1 ; this->k[0][1] = distCoefCal->K2 ; this->k[0][2] = distCoefCal->K3 ; this->k[0][3] = distCoefCal->P1 ;
}

void DetectorThread::setCropByCropRegionCalibrationStruct(std::shared_ptr<CropRegionCalibration> cropRegCal)
{
    this->topLeft = cv::Point(cropRegCal->TopLeftX,cropRegCal->TopLeftY);
    this->bottomRight = cv::Point(cropRegCal->BottomRightX,cropRegCal->BottomRightY);
}

void DetectorThread::setMTXBySphericalmatCalibrationStruct(std::shared_ptr<SphericalmatCalibration> spherMatCal )
{
    this->mtx[0][0] = spherMatCal->Fx   ;this->mtx[0][1] = spherMatCal->C1R2 ;this->mtx[0][2] = spherMatCal->Cx ;
    this->mtx[1][0] = spherMatCal->C2R1 ;this->mtx[1][1] = spherMatCal->Fy   ;this->mtx[1][2] = spherMatCal->Cy ;
    this->mtx[2][0] = spherMatCal->C3R1 ;this->mtx[2][1] = spherMatCal->C3R2 ;this->mtx[2][2] = spherMatCal->C3R3 ;
}

void DetectorThread::setRotateFlipCalibrationStruct(std::shared_ptr<RotationFlipCalibration> rotateflipCal )
{
    this->rotation = rotateflipCal->Rotate ;

    if(rotateflipCal->FlipH && rotateflipCal->FlipV)     this->flipcode = 2;
    else if(rotateflipCal->FlipH)        this->flipcode = 1;
    else if(rotateflipCal->FlipV)         this->flipcode = 0;
    else                  this->flipcode = -1;
}

DetectorThread::DetectorThread()
{
    try{
        auto armanclass = std::make_unique<ArmanClass>() ;
        this -> bitDepth = armanclass->getBitDepth() ;

        this->bgHisto = ImageProcessingProvider::getbgCvHisto(this -> bitDepth);
        DatabaseHandler *databaseHandler = new DatabaseHandler();
        detectorTypeLoader();

        this->k = cv::Mat_<double>(1,4);
        std::shared_ptr<DistortionCoefCalibration> distCoefCal=databaseHandler->getDistortioncoefCalibrationRAW(1);
        if (distCoefCal)
            setKByDistortionCoefCalibrationStruct(distCoefCal);
        this->mtx = cv::Mat_<double>(3,3);
        std::shared_ptr<SphericalmatCalibration> spherMatCal=databaseHandler->getSphericalmatCalibrationRAW(1);
        if (spherMatCal)
            setMTXBySphericalmatCalibrationStruct(spherMatCal);
        std::shared_ptr<CropRegionCalibration> cropRegCal=databaseHandler->getCropregionCalibrationRAW(1);
        if (cropRegCal)
            setCropByCropRegionCalibrationStruct(cropRegCal);
        this->scaleWidth = 1;

        this->scaleHeight = 1 ;

        this->perpectiveRemoveEnabled = false;

        this->distortionRemoveEnabled= false;

        this->calibrationModeEnabled= false;

        std::shared_ptr<RotationFlipCalibration> rotateflipCal=databaseHandler->getRotationflipCalibrationRAW(1);
        if (rotateflipCal)
            setRotateFlipCalibrationStruct(rotateflipCal);

        QVariant DetectorType = databaseHandler->getDetectorTypeCalibration() ;
        Json::Reader reader;
        Json::Value root;
        reader.parse((DetectorType.toString()).toStdString(), root, true);
        this -> binning = root["binning"].asInt() ;

        delete databaseHandler;
    }
    catch(...){

    }
}
void DetectorThread::initialize_camera()
{
    camera = std::make_shared<Pylon::CInstantCamera>(Pylon::CTlFactory::GetInstance().CreateFirstDevice());
    this->formatConverter.OutputPixelFormat = Pylon::PixelType_Mono8;
}

void DetectorThread::setExposure(float exposure)
{
    this->exposure = exposure;
}

void DetectorThread::setGain(float g)
{
    this->gain = g;
}

void DetectorThread::setLevel(int minValue, float gamma, int maxValue)
{
    Log("setMinValue:" + std::to_string(minValue));
    Log("setMaxValue:" + std::to_string(maxValue));
    Log("setLevelGAmma:" + std::to_string(gamma));

    if(minValue <= maxValue) {
        this->levelMin = minValue;
        this->levelMax = maxValue;
    }
    if (gamma <= 10.0 && gamma >= 0.0) {
        this->levelGamma = gamma;
    }
}

void DetectorThread::setHistogramEqualization(bool enable)
{
    this->HistoEqualEnable = enable;
}
void DetectorThread::setInvert(bool enable)
{
    this->InvertEnable = enable;
}

void DetectorThread::setSharpening(bool enable)
{
    this->SharpeningEnable = enable;
}

bool DetectorThread::getInvert()
{
    return this->InvertEnable;
}

void DetectorThread::setNormalization(bool enable)
{
    this->NormalizeEnable = enable;
}

void DetectorThread::setGainOffset(const cv::Mat& gain, const cv::Mat& offset)
{
    this->GainImage = gain.clone();
    this->OffsetImage = offset.clone();
}

void DetectorThread::setMTX(cv::Mat_<double> mtx)
{
    for(int i=0;i<3;i++)
        for(int j=0;j<3;j++)
            this->mtx[i][j]=mtx[i][j];
}

void DetectorThread::setK(cv::Mat_<double> k)
{
    for(int i=0;i<4;i++)
        this->k[0][i]=k[0][i];
}

void DetectorThread::setCrop(cv::Point topLeft , cv::Point bottomRight)
{
    this->topLeft = topLeft;
    this->bottomRight = bottomRight;
}

int  DetectorThread::getCropTopLeftX(){
    return this->topLeft.x;
}

int  DetectorThread::getCropTopLeftY(){
    return this->topLeft.y;
}

int  DetectorThread::getCropBottomRightX(){
    return this->bottomRight.x;
}

int  DetectorThread::getCropBottomRightY(){
    return this->bottomRight.y;
}

void DetectorThread::enableCrop(bool value)
{
    this->cropEnabled = value;
}

void DetectorThread::enablePespective(bool value)
{
    this->perpectiveRemoveEnabled = value;
}

void DetectorThread::enableDistortion(bool value)
{
    this->distortionRemoveEnabled = value;
}

void DetectorThread::setCalibrationMode(bool value)
{
    this->calibrationModeEnabled = value;
}

void DetectorThread::setCalibrationBgImageSize(uint32_t width , uint32_t height)
{
    this->calibrationBgImageWidth = width;
    this->calibrationBgImageHeight = height;
}

void DetectorThread::setMedianImage(int m)
{
    this->MedianImage = m;
}

void DetectorThread::setflipcode(int flipcode){
    this->flipcode=flipcode;
}

void DetectorThread::setRotation(int rotation){
    this->rotation=rotation;
}

void DetectorThread::setDetectorTypeCalibrationStruct(std::shared_ptr<DetectorTypeCalibration> detectorTypeCal)
{
    this -> detectorType = (detectorTypeCal->type  == "USB") ? DetectorType::USB : DetectorType::RJ45 ;
}


int DetectorThread::getDetectorType() const
{
    return detectorType;
}

int DetectorThread::detectorTypeLoader()
{
    try{
        DatabaseHandler *databaseHandler = new DatabaseHandler();
        std::shared_ptr<DetectorTypeCalibration> detectorTypeCal=databaseHandler-> getDetectorTypeCalibrationRAW();
        delete databaseHandler;
        if (detectorTypeCal){
            setDetectorTypeCalibrationStruct(detectorTypeCal) ;
            return 0;
        }
        else return -1;
    }
    catch(...){
    }
}

void DetectorThread::setTmpDirectory(const std::string &newTmpDirectory)
{
    tmpDirectory = newTmpDirectory;
}

void DetectorThread::setBinning(int newBinning)
{
    mx.lock();
    binning = newBinning;
    mx.unlock();
}

void DetectorThread::setAverageImaging(bool newAverageImaging)
{
    mx.lock();
    averageImaging = newAverageImaging;
    mx.unlock();
}

void DetectorThread::setAverageImagingCount(int newAverageImagingCount)
{
    mx.lock();
    averageImagingCount = newAverageImagingCount;
    averageImagingRemind = newAverageImagingCount;
    mx.unlock();
}

void DetectorThread::setAverageImagingExposure(int newAverageImagingExposure)
{
    mx.lock();
    averageImagingExposure = newAverageImagingExposure;
    mx.unlock();
}

cv::Mat DetectorThread::getOpenCvAverageImage()
{
    mx.lock();
    auto im = openCvAverageImage.clone();
    mx.unlock();

    return im;
}

void DetectorThread::setAverageImagingProjectId(int newAverageImagingProjectId)
{
    mx.lock();
    averageImagingProjectId = newAverageImagingProjectId;
    mx.unlock();
}

void DetectorThread::setAverageImagingCancle(bool newAverageImagingCancle)
{
    mx.lock();
    averageImagingCancle = newAverageImagingCancle;
    mx.unlock();
}

void DetectorThread::setContrast(int newContrast)
{
    mx.lock();
    contrast = newContrast;
    mx.unlock();
}


int DetectorThread::getRotation(){
    return this->rotation ;
}

float DetectorThread::getExposure()
{
    return this->exposure;
}

float DetectorThread::getGain()
{
    return this->gain;
}

float DetectorThread::getTemprature()
{
    return this->temprature;
}

cv::Mat DetectorThread::getImage()
{
    mx.lock();
    auto im = openCvImage.clone();
    mx.unlock();

    return im;
}

DetectorThread::CameraMode DetectorThread::getCameraMode()
{
    return (DEBUG_MODE)?DetectorThread::CameraMode::Started:cameraMode;
}

void DetectorThread::setDetectorSize( uint32_t detectorWidth , uint32_t detectorHeight )
{
    this->detectorHeight = detectorHeight ;
    this->detectorWidth = detectorWidth ;
}

float DetectorThread::getScaleWidth()
{
    return this->scaleWidth ;
}

float DetectorThread::getScaleHeight()
{
    return this->scaleHeight ;

}

void DetectorThread::updateScale()
{
    this->scaleWidth = ((float)this->detectorWidth/this->calibrationBgImageWidth) < 1.0  ? 1 : ((float)this->detectorWidth/this->calibrationBgImageWidth) ;
    this->scaleHeight = ((float)this->detectorHeight/this->calibrationBgImageHeight)< 1.0  ? 1 : ((float)this->detectorHeight/this->calibrationBgImageHeight) ; ;

}

void DetectorThread::run() {
    while(true){
        try{
            usleep(1000000);
            if(cameraMode == CameraMode::Stopped)
            {
                continue;
            }

            Pylon::CGrabResultPtr ptrGrabResult;
            Pylon::CPylonImage pylonImage;

            while(cameraMode == CameraMode::Started)
            {
                mx.lock();

                // check the camera mode
                if(cameraMode != CameraMode::Started)
                {
                    mx.unlock();
                    break;
                }

                // check the camera
                if (camera == nullptr || !camera->IsGrabbing())
                {
                    mx.unlock();
                    break;
                }

                // Get the camera node in order to access camera parameters
                GenApi::INodeMap &nodeMap = camera->GetNodeMap();

                config_camera_p(nodeMap, this->exposure, this->gain);

                camera->RetrieveResult(10000, ptrGrabResult, Pylon::TimeoutHandling_ThrowException);

                if(averageImaging) {
                    std::this_thread::sleep_for(std::chrono::milliseconds(averageImagingExposure));
                }

                if (ptrGrabResult->GrabSucceeded())
                {
                    formatConverter.Convert(pylonImage, ptrGrabResult);
                    if (this -> bitDepth == 16) {
                        Pylon::CImagePersistence::Save(Pylon::EImageFileFormat::ImageFileFormat_Tiff , (this->tmpDirectory+"raw.tiff").c_str() ,ptrGrabResult);
                        openCvImage = cv::imread(this->tmpDirectory+"raw.tiff", cv::IMREAD_UNCHANGED) ;
                    } else {
                        openCvImage = cv::Mat(ptrGrabResult->GetHeight(), ptrGrabResult->GetWidth(), CV_8UC1, (uint8_t *)pylonImage.GetBuffer());
                    }

                    setDetectorSize(openCvImage.cols , openCvImage.rows );

                    if(this->calibrationModeEnabled)
                    {
                        Log("Detector LOG: calibrationModeEnabled");

                        //distortion remover forced
                        if(this->distortionRemoveEnabled )
                        {
                            Log("Detector LOG: distortionRemoveEnabled");
                            imageprocessing::remove_distortion(openCvImage, openCvImage, this->mtx, this->k);
                        }

                        //cropping forced
                        if(this->cropEnabled)
                        {
                            Log("Detector LOG: cropEnabled");
                            cv::Rect crop_region(this->topLeft,this->bottomRight);
                            imageprocessing::remove_border(openCvImage, openCvImage,crop_region);
                            Log("Crop Region: " + std::to_string(topLeft.x) + " , " + std::to_string(topLeft.y) + ")( " + std::to_string(bottomRight.x) + " , " + std::to_string(bottomRight.y));

                        }

                        //perspective remover
                        if(this->perpectiveRemoveEnabled)
                        {
                            //do perpective remove operation here , now we do not use perspective for invisible image .
                        }

                        setDetectorSize(openCvImage.cols , openCvImage.rows );
                        Log("Detector Size: " + std::to_string(openCvImage.cols) + " : " +std::to_string(openCvImage.rows));

                        updateScale();
                    }
                    else{
                        cv::Mat dist;
                        cv::Mat_<double> mtx(3,3);
                        cv::Mat_<double> K(1,4);
                        if (binning == 2) {
                            imageprocessing::remove_distortion(openCvImage, openCvImage, this->mtx, this->k);

                            Log("Logical err: " + std::to_string(openCvImage.cols) + " : " +std::to_string(openCvImage.rows));

                            // crop image
                            cv::Rect crop_region(this->topLeft,this->bottomRight);
                            imageprocessing::remove_border(openCvImage, openCvImage,crop_region);
                        }
                    }
                        //rotate image
                        cv::rotate(openCvImage,openCvImage,cv::ROTATE_180);
                        if(this->rotation!=-1) cv::rotate(openCvImage,openCvImage,this->rotation);


                        //flip image
                        if(this->flipcode>=-1 && this->flipcode<=1)
                            cv::flip(openCvImage, openCvImage,this->flipcode);

                        // level image
                        imageprocessing::adjust_level(openCvImage, openCvImage, levelMin,levelMax, levelGamma, true, this -> bitDepth);

                    // normalization image
                    if(NormalizeEnable)
                    {
                        if(GainImage.empty())
                        {
                            std::cout<<"GainImage is empty"<<std::endl;
                        }

                        if(OffsetImage.empty())
                        {
                            std::cout<<"OffsetImage is empty"<<std::endl;
                        }

                        cv::Mat normalizedImage;
                        imageprocessing::normalize_and_integrate_single_image(this->openCvImage, normalizedImage, GainImage, OffsetImage);
                        this->openCvImage = normalizedImage.clone();

                    }

//                    if (averageImaging) {
//                        std::vector<cv::Mat> cvMImageStack;
//                        for (int i = 0 ; i < averageImagingCount ; i++) {
//                            if (this -> averageImagingCancle){
//                                this -> averageImagingCancle = false ;
//                                goto lable2 ;
//                            }
//                            std::this_thread::sleep_for(std::chrono::milliseconds(averageImagingExposure));
//                            if(InvertEnable){
//                                imageprocessing::Invert(this->openCvImage, this->openCvImage);
//                                cv::imwrite("/home/qc/ws/sw/image/" + std::to_string(i) + ".tiff",this->openCvImage) ;
//                            }
//                            if(MedianImage != 1)
//                            {
//                                cv::medianBlur(this->openCvImage, this->openCvImage, MedianImage);
//                            }
//                            if(HistoEqualEnable)
//                            {
//                                cv::equalizeHist(this->openCvImage, this->openCvImage);
//                            }
//                            if(SharpeningEnable)
//                            {
//                                imageprocessing::adjust_sharpenning(this->openCvImage, this->openCvImage, 1.8 , 6);
//                            }
//                            cvMImageStack.push_back(this->openCvImage) ;
//                            emit signalAverageImagingProcces(averageImagingCount - i) ;
//                        }
//                        imageprocessing::average_of_images(cvMImageStack , this->openCvAverageImage) ;
//                        emit signalAverageImagingEnd(this -> averageImagingProjectId , this -> averageImagingCount , this -> averageImagingExposure) ;
//lable2:
//                        this -> averageImaging = false ;
//                    }

                    if(InvertEnable){
                        cv::Mat invertedImage;
                        imageprocessing::Invert(this->openCvImage, invertedImage);
                        this->openCvImage = invertedImage.clone();
                    }

                    // median image
                    if(MedianImage != 1)
                    {
                        cv::medianBlur(this->openCvImage, this->openCvImage, MedianImage);
                    }
                    if(HistoEqualEnable)
                    {
                        cv::equalizeHist(this->openCvImage, this->openCvImage);
                    }
                    if(SharpeningEnable)
                    {
                        imageprocessing::adjust_sharpenning(this->openCvImage, this->openCvImage, 1.8 , 6);
                    }

                    if(averageImaging) {
                        if (averageImagingRemind > 0) {
                            averageImagingRemind -- ;
                            cv::convertScaleAbs(this->openCvImage,this->openCvImage, 255.0 / 65535.0) ;
                            imageprocessing::adjust_contrast(this->openCvImage, this->openCvImage, this -> contrast);
                            cv::imwrite(this->tmpDirectory + std::to_string(averageImagingRemind)+ ".tiff", this->openCvImage) ;
                            emit signalAverageImagingProcces(averageImagingRemind) ;
                        } else {
                            imageprocessing::average_of_images(this->tmpDirectory , averageImagingCount , this->openCvAverageImage) ;
                            emit signalAverageImagingEnd(this -> averageImagingProjectId , this -> averageImagingCount , this -> averageImagingExposure) ;
                            averageImaging = false ;
                        }
                    }

                    cv::Mat histo;

                    imageprocessing::calculate_histogram(this->bgHisto ,openCvImage, histo,this -> bitDepth);

                    QImage qimage = convertCvImageToQImage(openCvImage , (this -> bitDepth == 16)?QImage::Format::Format_Grayscale16 : QImage::Format::Format_Indexed8) ;
                    QImage qhisto = convertCvImageToQImage(histo , QImage::Format::Format_BGR888) ;
                    cv::imwrite(this->tmpDirectory+"histo.tiff" , histo) ;

                    //Log("emit signal to ui");
                    emit signalResultBody(qimage, qhisto);
                }
                mx.unlock();
                // wait a little after unlocking to make the mutex lockable by another
                usleep(1000);

            }
        }
        catch (Pylon::LogicalErrorException &e)
        {
            emit signalDeviceError(BASLER_ERROR_LOGICAL, QString(e.what()));
            Log("Logical err: " + std::string(e.what()));
            mx.unlock();
            stopCamera();
        }
        catch (Pylon::AccessException &e)
        {
            emit signalDeviceError(BASLER_ERROR_ACCESS, QString(e.what()));
            Log("Access err: " + std::string(e.what()));
            mx.unlock();
            stopCamera();
        }
        catch (Pylon::RuntimeException &e)
        {
            emit signalDeviceError(BASLER_ERROR_RUNTIME, QString(e.what()));
            Log("Runtime err: " + std::string(e.what()));
            mx.unlock();
            stopCamera();
        }
        catch (Pylon::GenericException &e)
        {
            emit signalDeviceError(BASLER_ERROR_GENERIC, QString(e.what()));
            Log("Generic err: " + std::string(e.what()));
            mx.unlock();
            stopCamera();
        }
        catch (std::exception &e)
        {
            emit signalDeviceError(BASLER_ERROR_EXCEPTION, QString(e.what()));
            Log("Exception err: " + std::string(e.what()));
            mx.unlock();
            stopCamera();
        }
        catch(...)
        {
            emit signalDeviceError(BASLER_ERROR_EXCEPTION, QString("unknown error"));
            Log("Exception error: unknown error");
            stopCamera();
        }
    }

}

void DetectorThread::startCamera()
{
    if(cameraMode != CameraMode::Stopped)
        return;

    mx.lock();
    try{


        Log("starting camera");

        Pylon::PylonInitialize();

        if(camera == nullptr)
        {
            Log("initializing camera");
            initialize_camera();
        }

        // Open the camera before accessing any parameters
        camera->Open();



        // apply parameters to camera
        GenApi::INodeMap &nodeMap = camera->GetNodeMap();


        Log("Using device: " + std::string(camera->GetDeviceInfo().GetVendorName()));
        Log("Model: " + std::string(camera->GetDeviceInfo().GetModelName()));

        config_camera(nodeMap , this -> binning);

        // Get the current device temperature

        if (this -> detectorType) {
            this->temprature  = Pylon::CFloatParameter(nodeMap, "TemperatureAbs").GetValue();
        }
        else {
            this->temprature  = Pylon::CFloatParameter(nodeMap, "DeviceTemperature").GetValue();
        }

        camera->MaxNumBuffer = 5;


        int grabbedImages = 0;

        cv::VideoWriter cvVideoCreator;
        cv::Mat openCvImage;

        camera->StartGrabbing(Pylon::GrabStrategy_LatestImageOnly);
        cameraMode = CameraMode::Started;


    }
    catch (Pylon::LogicalErrorException &e)
    {
        emit signalDeviceError(BASLER_ERROR_LOGICAL, QString(e.what()));
        Log("Logical err: " + std::string(e.what()));
    }
    catch (Pylon::AccessException &e)
    {
        emit signalDeviceError(BASLER_ERROR_ACCESS, QString(e.what()));
        Log("Access err: " + std::string(e.what()));
    }
    catch (Pylon::RuntimeException &e)
    {
        emit signalDeviceError(BASLER_ERROR_RUNTIME, QString(e.what()));
        Log("Runtime err: " + std::string(e.what()));
    }
    catch (Pylon::GenericException &e)
    {
        emit signalDeviceError(BASLER_ERROR_GENERIC, QString(e.what()));
        Log("Generic err: " + std::string(e.what()));
    }
    catch (std::exception &e)
    {
        emit signalDeviceError(BASLER_ERROR_EXCEPTION, QString(e.what()));
        Log("Exception err: " + std::string(e.what()));
    }
    catch(...)
    {
        emit signalDeviceError(BASLER_ERROR_EXCEPTION, QString("unknown error"));
        Log("Exception error: unknown error");
    }

    mx.unlock();
}

void DetectorThread::stopCamera()
{
    if(cameraMode != CameraMode::Started)
        return;

    try {

        mx.lock();

        cameraMode = CameraMode::Stopped;
        camera->StopGrabbing();
        camera->Close();

        Log("Camera stoped");

        //Pylon::PylonTerminate();
    }
    catch (Pylon::LogicalErrorException &e)
    {
        emit signalDeviceError(BASLER_ERROR_LOGICAL, QString(e.what()));
        Log("Logical err: " + std::string(e.what()));
    }
    catch (Pylon::AccessException &e)
    {
        emit signalDeviceError(BASLER_ERROR_ACCESS, QString(e.what()));
        Log("Access err: " + std::string(e.what()));
    }
    catch (Pylon::RuntimeException &e)
    {
        emit signalDeviceError(BASLER_ERROR_RUNTIME, QString(e.what()));
        Log("Runtime err: " + std::string(e.what()));
    }
    catch (Pylon::GenericException &e)
    {
        emit signalDeviceError(BASLER_ERROR_GENERIC, QString(e.what()));
        Log("Generic err: " + std::string(e.what()));
    }
    catch (std::exception &e)
    {
        emit signalDeviceError(BASLER_ERROR_EXCEPTION, QString(e.what()));
        Log("Exception err: " + std::string(e.what()));
    }
    catch(...)
    {
        emit signalDeviceError(BASLER_ERROR_EXCEPTION, QString("unknown error"));
        Log("Exception error: unknown error");
    }

    mx.unlock();
}
