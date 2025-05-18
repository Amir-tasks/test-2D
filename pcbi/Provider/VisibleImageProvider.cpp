#include "pcbi/Provider/VisibleImageProvider.h"
#include <fmt/core.h>


// try to make directory using mkdir commands with -p flag
void checkOrCreateDirectoryVisibleImage(const std::string &d)
{
    system(fmt::format("mkdir -p {}", d).c_str());
}


VisibleImageProvider::VisibleImageProvider(const std::string &uri, const string &rootProject, const string &originalExtension, const string &thumbnailExtension)
    : file(rootProject, originalExtension, thumbnailExtension), QQuickImageProvider(QQmlImageProviderBase::Image)
    , ipCameraThread(uri) ,  RootProject(rootProject), OriginalExtension(originalExtension), ThumbnailExtension(thumbnailExtension){

    QObject::connect(&ipCameraThread, SIGNAL(signalResultBody(QImage)), this, SLOT(slotSetNewFrame(QImage)));

    ipCameraThread.start();
    ipCameraThread.startCamera();
}

void VisibleImageProvider::Log(std::string s)
{
#if defined DEBUG_IPCAMERA || defined DEBUG
    std::cout << "Visible Camera Provider: " << s.c_str() << std::endl;
#endif
}

QImage VisibleImageProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize)
{
    QString s = id.split("/")[0];

    if (s == "image" && !this->image .isNull())
        return this->image;
    else if(s == "table" && !this->tableImage.isNull())
        return this->tableImage;
    else if(s == "undistored" && !this->undistoredImage.isNull())
        return this->undistoredImage;

    return getBlackImage();
}



void VisibleImageProvider::startCamera()
{
    ipCameraThread.startCamera();
}

void VisibleImageProvider::stopCamera()
{
    ipCameraThread.stopCamera();
}

bool VisibleImageProvider::setCameraUri(QString uri)
{
    ipCameraThread.stopCamera();

    return ipCameraThread.setUri(uri.toStdString());
}


void VisibleImageProvider::captureTable()
{
    Log("VisibleImageProvider-11");
    ipCameraThread.captureTable();
    Log("VisibleImageProvider-2");
    cv::Mat m = ipCameraThread.getTableImage();
    cv::Mat m1 = ipCameraThread.getUnDistoredImagesImage() ;
    Log("VisibleImageProvider-3");

    tableImage = QImage((const uchar*)m.data, m.cols, m.rows, m.step, QImage::Format::Format_BGR888);
    undistoredImage = QImage((const uchar*)m1.data, m1.cols, m1.rows, m1.step, QImage::Format::Format_BGR888);

    Log("VisibleImageProvider-4");
    emit signalNewTableReady();
    emit signalNewUndistoredFramReady();
    Log("VisibleImageProvider-5");
}

QString VisibleImageProvider::captureVisiable(int projectId , bool calibration)
{
    // define a unique filename for captured image using datetime
    std::time_t t = std::time(0);
    std::tm *now = std::localtime(&t);
    auto filename =  fmt::format("{}{:02d}{:02d}-{:02d}{:02d}{:02d}", now->tm_year + 1900, now->tm_mon + 1, now->tm_mday,now->tm_hour, now->tm_min, now->tm_sec , now->tm_sec/1000);

    if (calibration) {
        bool storeImageIsSuccessfully = false ;
        cv::Mat cvImage = ipCameraThread.getCvImage() ;
        if (cvImage.empty())
            return "" ;

        auto destionationDirectory = this ->rootProjectPath+ "/fishEyes/" ;
        checkOrCreateDirectoryVisibleImage(destionationDirectory) ;
        destionationDirectory +=  filename + OriginalExtension;
        storeImageIsSuccessfully = cv::imwrite(destionationDirectory.c_str(), cvImage);

        if (storeImageIsSuccessfully)
            emit signalVisibleImageStored() ;
        else
            emit signalVisibleImageNotStored() ;

        return QString(filename.c_str());
    } else {
        auto directory = RootProject + std::to_string(projectId) + "/org/";
        auto thumbDirectory = RootProject + std::to_string(projectId) + "/thumb/";

        // check the directory
        checkOrCreateDirectoryVisibleImage(directory);
        checkOrCreateDirectoryVisibleImage(thumbDirectory);
        // append filename to directory
        directory += filename + OriginalExtension;
        thumbDirectory += filename + ThumbnailExtension;
        cv::Mat cvImage;
        if(DEBUG_MODE){
            cvImage=cv::Mat::zeros(1900,1900,CV_8UC1);
            for (int i = 0; i < 100; i++){
                int s=rand()%2;
                cv::Point p1(rand()%3000,rand()%3000),p2(rand()%3000,rand()%3000);
                if(s==0) cv::line(cvImage,p1,p2,200);
                else cv::circle(cvImage,p1,200,200);
            }
        }
        else {
            ipCameraThread.captureTable();
            cvImage = ipCameraThread.getCvTableImage();

            if (cvImage.empty())
            {
                Log("image getted from ip camera is empty");
                return "";
            }

        }

        cv::imwrite(directory.c_str(), cvImage);
        cv::imwrite(thumbDirectory.c_str(), cvImage);

        return QString(filename.c_str());
    }
}

void VisibleImageProvider::setrotation(int rotation)
{
    if(rotation==90) ipCameraThread.setRotation(0);
    else if(rotation==180) ipCameraThread.setRotation(1);
    else if(rotation==-90) ipCameraThread.setRotation(2);
    else ipCameraThread.setRotation(-1);
}

void VisibleImageProvider::setflip(bool horiz, bool vert)
{
    if(horiz && vert)     ipCameraThread.setflipcode(2);
    else if(horiz)        ipCameraThread.setflipcode(1);
    else if(vert)         ipCameraThread.setflipcode(0);
    else                  ipCameraThread.setflipcode(-1);
}

int VisibleImageProvider::getrotation()
{
    return ipCameraThread.getRotation();
}


QImage VisibleImageProvider::getBlackImage()
{
    QImage *img = new QImage(1, 1, QImage::Format_RGB888); //QImage::Format_Mono);
    img->fill(Qt::black);
    return *img;
}

void VisibleImageProvider::slotSetNewFrame(const QImage &image)
{
    //qDebug() << "slotSetNewFrame called";

    if(image.isNull())
    {
        qDebug() << "image is null";
    }

    if (ipCameraThread.getCameraMode() == IPCameraThread::CameraMode::Started && !image.isNull())
    {
        // update the last image captured if they arent null
        this->image = image;

        emit signalNewFrameReady();
    }
}
