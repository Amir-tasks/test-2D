#include "RealtimeImageProvider.h"
#include <QCalendar>
#include <iostream>
#include <ctime>
#include <chrono>
#include <thread>
#include <fmt/core.h>

#include <opencv2/opencv.hpp>
#include <pylon/PylonIncludes.h>

// try to make directory using mkdir commands with -p flag
void checkOrCreateDirectory(const std::string &d)
{
    system(fmt::format("mkdir -p {}", d).c_str());
}

RealtimeImageProvider::RealtimeImageProvider(const std::string &rootProject, const std::string &originalExtension, const std::string &thumbnailExtension)
    : file(rootProject, originalExtension, thumbnailExtension), QQuickImageProvider(QQmlImageProviderBase::Image), RootProject(rootProject), OriginalExtension(originalExtension), ThumbnailExtension(thumbnailExtension)
{
    // connect signal and slot between `RealtimeImageProvider` and `DetectorThread`
    QObject::connect(&detectorThread, SIGNAL(signalResultBody(QImage, QImage)), this, SLOT(slotSetNewFrame(QImage, QImage)));
    QObject::connect(&detectorThread, SIGNAL(signalDeviceError(int, QString)), this, SLOT(slotDeviceError(int, QString)));
    QObject::connect(&detectorThread, SIGNAL(signalAverageImagingEnd(int,int,int)), this, SLOT(slotSaveAverage(int,int,int)));
    QObject::connect(&detectorThread, SIGNAL(signalAverageImagingProcces(int)), this, SLOT(slotRemindingAverage(int)));

    // check for existin .TMP directory for storing raw images .
    auto tmpDirectory = RootProject + ".TMP/" ;
    checkOrCreateDirectory(tmpDirectory) ;
    detectorThread.setTmpDirectory(tmpDirectory) ;

    detectorThread.start();
}

void RealtimeImageProvider::Log(std::string s)
{
#if defined DEBUG_DETECTOR || defined DEBUG
    std::cout << "REAL TIME IMAGE PROVIDER:  " << s.c_str() << std::endl;
#endif
}

QImage RealtimeImageProvider::getBlackImage()
{
    QImage *img = new QImage(1, 1, QImage::Format_Indexed8); //QImage::Format_Mono);
    img->fill(Qt::red);
    return *img;
}

QImage RealtimeImageProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize)
{
    try {
        QString s = id.split("/")[0];

        if (s == "image" && !this->image .isNull())
            return this->image;
        if (s == "histo" && !this->histo.isNull())
            return this->histo;
        //    else if (s == "thumb_matrix")
        //        return this->thumbMatrix;
        //    else
        //        return this->image;


    }  catch (std::exception &e) {
        Log("error in request image: " + std::string(e.what()));
        emit signalError(QString::fromUtf8("error"));
    }
    return getBlackImage();
}

void RealtimeImageProvider::setGain(float g)
{
    qDebug() << "realtime image provider set gain";
    detectorThread.setGain(g);
}

void RealtimeImageProvider::setExposure(float e)
{
    qDebug() << "realtime image provider set exposure";
    detectorThread.setExposure(e);
}


int RealtimeImageProvider::getExposure()
{
    return detectorThread.getExposure();
}

int RealtimeImageProvider::getGain()
{
    return detectorThread.getGain();
}

float RealtimeImageProvider::getTemprature()
{
    return detectorThread.getTemprature();
}

void RealtimeImageProvider::startCamera()
{
    qDebug() << "realtime image provider start";
    detectorThread.startCamera();
}

void RealtimeImageProvider::stopCamera()
{
    qDebug() << "realtime image provider stop";
    detectorThread.stopCamera();

    this->image = getBlackImage();
    this->histo = getBlackImage();
}

void RealtimeImageProvider::setHistogramEqualization(bool enable)
{
    detectorThread.setHistogramEqualization(enable);
}

void RealtimeImageProvider::setInvert(bool enable)
{
    detectorThread.setInvert(enable);
}

bool RealtimeImageProvider::getInvert()
{
    return detectorThread.getInvert();
}

void RealtimeImageProvider::setSharpening(bool enable)
{
    detectorThread.setSharpening(enable);
}

void RealtimeImageProvider::initializeAll()
{

}

void RealtimeImageProvider::setMTX(double fx,double c1r2,double cx,double c2r1,double fy,double cy,double c3r1,double c3r2,double c3r3)
{
    cv::Mat_<double> mtx(3,3);
    mtx[0][0]=fx;mtx[0][1]=c1r2;mtx[0][2]=cx;
    mtx[1][0]=c2r1;mtx[1][1]=fy;mtx[1][2]=cy;
    mtx[2][0]=c3r1;mtx[2][1]=c3r2;mtx[2][2]=c3r3;
    detectorThread.setMTX(mtx);
}

void RealtimeImageProvider::setK(double k1,double k2,double k3,double p1){
    cv::Mat_<double> k(1,4);
    k[0][0]=k1;k[0][1]=k2;k[0][2]=k3;k[0][3]=p1;
    detectorThread.setK(k);

}

void RealtimeImageProvider::enableCrop(bool value){
    detectorThread.enableCrop(value);
}

void RealtimeImageProvider::enablePespective(bool value){
    detectorThread.enablePespective(value);
}

void RealtimeImageProvider::enableDistortion(bool value){
    detectorThread.enableDistortion(value);
}

void RealtimeImageProvider::setCalibrationMode(bool value){
    detectorThread.setCalibrationMode(value);
}

void RealtimeImageProvider::setCrop(int topLeftX , int topLeftY , int bottomRightX ,int bottomRightY)
{
    detectorThread.setCrop(cv::Point(topLeftX,topLeftY) , cv::Point(bottomRightX,bottomRightY));
}

int  RealtimeImageProvider::getCropTopLeftX(){
    return detectorThread.getCropTopLeftX();
}
int  RealtimeImageProvider::getCropTopLeftY(){
    return detectorThread.getCropTopLeftY();
}
int  RealtimeImageProvider::getCropBottomRightX(){
    return detectorThread.getCropBottomRightX();
}
int  RealtimeImageProvider::getCropBottomRightY(){
    return detectorThread.getCropBottomRightY();
}

void RealtimeImageProvider::setCalibrationBgImageSize(int width , int height)
{
    detectorThread.setCalibrationBgImageSize(width, height);
}

void RealtimeImageProvider::setflip(bool horiz,bool vert){
    if(horiz && vert)     detectorThread.setflipcode(2);
    else if(horiz)        detectorThread.setflipcode(1);
    else if(vert)         detectorThread.setflipcode(0);
    else                  detectorThread.setflipcode(-1);
}

void RealtimeImageProvider::setrotation(int rotation){
    if(rotation==90) detectorThread.setRotation(0);
    else if(rotation==180) detectorThread.setRotation(1);
    else if(rotation==-90) detectorThread.setRotation(2);
    else detectorThread.setRotation(-1);

}

int RealtimeImageProvider::getrotation(){
    return detectorThread.getRotation();
}

int RealtimeImageProvider::getDetectorType()
{
    int errorcode=detectorThread.detectorTypeLoader() ;
    if(errorcode) return errorcode;
    return detectorThread.getDetectorType();
}

void RealtimeImageProvider::setDetectorBinning(const int binning)
{
    detectorThread.setBinning(binning) ;
}

void RealtimeImageProvider::averageImagingCancle(bool averageImaging)
{
    detectorThread.setAverageImagingCancle(averageImaging) ;
}

void RealtimeImageProvider::setContrast(int contrast)
{
    detectorThread.setContrast(contrast) ;
}



bool RealtimeImageProvider::setNormalization(bool enable, int projectId)
{
    detectorThread.setNormalization(enable);

    cv::Mat gainImage = cv::imread(file.getGainPath(projectId).c_str(), cv::IMREAD_UNCHANGED);
    cv::Mat offsetImage = cv::imread(file.getOffsetPath(projectId).c_str(), cv::IMREAD_UNCHANGED);

    detectorThread.setGainOffset(gainImage, offsetImage);

    return true;
}

void RealtimeImageProvider::setMedianImage(int median)
{
    detectorThread.setMedianImage(median);
}

int RealtimeImageProvider::captureGain(int projectId)
{
    try{
        auto directory = RootProject + std::to_string(projectId);

        // check the directory
        checkOrCreateDirectory(directory);

        // append filename to directory
        directory += "/gain" + OriginalExtension;

        auto cvImage = detectorThread.getImage();
        cv::imwrite(directory.c_str(), cvImage);
        return 0;
    }
    catch(...){
        Log("Exception in RealtimeImageProvider::captureGain");
        return -1;
    }
}

int RealtimeImageProvider::captureOffset(int projectId)
{
    try{
        auto directory = RootProject + std::to_string(projectId);

        // check the directory
        checkOrCreateDirectory(directory);

        // append filename to directory
        directory += "/offset" + OriginalExtension;

        auto cvImage = detectorThread.getImage();
        cv::imwrite(directory.c_str(), cvImage);
        //this->image.save(QString(directory.c_str()));
        return 0;
    }
    catch(...){
        Log("Exception in RealtimeImageProvider::captureOffset");
        return -1;
    }
}

void RealtimeImageProvider::addNewImage(int projectImageId)
{
    emit signalNewNormalCapture(projectImageId);
}

QString RealtimeImageProvider::captureNormal(int projectId)
{
    // define a unique filename for captured image using datetime
    QCalendar calendar(QCalendar::System::Jalali);
    QDate today = QDate::currentDate();

    QCalendar::YearMonthDay ymd = calendar.partsFromDate(today);

    std::time_t t = std::time(0);
    std::tm *now = std::localtime(&t);
    //    auto filename =  fmt::format("{}{:02d}{:02d}-{:02d}{:02d}{:02d}{:02d}", now->tm_year + 1900, now->tm_mon + 1, now->tm_mday,now->tm_hour, now->tm_min, now->tm_sec,now->tm_sec/1000);
    auto filename =  fmt::format("{}{:02d}{:02d}-{:02d}{:02d}{:02d}{:02d}", ymd.year, ymd.month, ymd.day,now->tm_hour, now->tm_min, now->tm_sec,now->tm_sec/1000);
    auto directory = RootProject + std::to_string(projectId) + "/org/";
    auto thumbDirectory = RootProject + std::to_string(projectId) + "/thumb/";

    // check the directory
    checkOrCreateDirectory(directory);
    checkOrCreateDirectory(thumbDirectory);

    // append filename to directory
    directory += filename + OriginalExtension;
    thumbDirectory += filename + ThumbnailExtension;

    cv::Mat cvImage;
    if(DEBUG_MODE){
        cvImage=cv::Mat::zeros(1900,1900,CV_8UC1);
        for (int i = 0; i < 100; i++){
            int s=rand()%2;
            cv::Point p1(rand()%1900,rand()%1900),p2(rand()%1900,rand()%1900);
            if(s==0) cv::line(cvImage,p1,p2,200);
            else cv::circle(cvImage,p1,200,200);
        }

    }
    else cvImage= detectorThread.getImage();

    if (cvImage.empty())
    {
        Log("image getted from detector is empty");
        return "";
    }

    cv::imwrite(directory.c_str(), cvImage);
    if (cvImage.depth() == 2) {
        // convert 16 bit image to 8 bit image for storing in .jpg format
        cv::convertScaleAbs(cvImage,cvImage,255.0 / 65535.0) ;
    }
    cv::imwrite(thumbDirectory.c_str(), cvImage);
    sleep(1);
    return QString(filename.c_str());
}

void RealtimeImageProvider::captureAverage(int projectId , int count , int exposureTime)
{
    detectorThread.setAverageImagingCount(count) ;
    detectorThread.setAverageImagingExposure(exposureTime/1000) ;
    detectorThread.setAverageImagingProjectId(projectId) ;
    detectorThread.setAverageImagingCancle(false);
    detectorThread.setAverageImaging(true);
}

void RealtimeImageProvider::slotSaveAverage(int projectId, int count, int exposureTime)
{
    // define a unique filename for captured image using datetime
    QCalendar calendar(QCalendar::System::Jalali);
    QDate today = QDate::currentDate();

    QCalendar::YearMonthDay ymd = calendar.partsFromDate(today);

    std::time_t t = std::time(0);
    std::tm *now = std::localtime(&t);
    auto filename =  fmt::format("{}{:02d}{:02d}-{:02d}{:02d}{:02d}{:02d}", ymd.year, ymd.month, ymd.day,now->tm_hour, now->tm_min, now->tm_sec,now->tm_sec/1000);
    auto directory = RootProject + std::to_string(projectId) + "/org/";
    auto thumbDirectory = RootProject + std::to_string(projectId) + "/thumb/";

    // check the directory
    checkOrCreateDirectory(directory);
    checkOrCreateDirectory(thumbDirectory);

    // append filename to directory
    directory += filename + OriginalExtension;
    thumbDirectory += filename + ThumbnailExtension;

    cv::Mat cvImage = detectorThread.getOpenCvAverageImage() ;

    if (cvImage.empty())
    {
        Log("average image getted from detector is empty");
        emit signalAverageImagingEnd("") ;
        return;
    }

    cv::imwrite(directory.c_str(), cvImage);
    if (cvImage.depth() == 2) {
        // convert 16 bit image to 8 bit image for storing in .jpg format
        cv::convertScaleAbs(cvImage,cvImage,255.0 / 65535.0) ;
    }
    cv::imwrite(thumbDirectory.c_str(), cvImage);
    sleep(1);

    emit signalAverageImagingEnd(QString(filename.c_str())) ;
}

void RealtimeImageProvider::slotRemindingAverage(int count)
{
    emit signalAverageImagingProcces(count);
}

void RealtimeImageProvider::setLevel(int minValue, float gamma, int maxValue)
{
    detectorThread.setLevel(minValue, gamma, maxValue);
}



void RealtimeImageProvider::slotSetNewFrame(const QImage &image, const QImage &histo)
{
    try {
        if(image.isNull())
        {
            qDebug() << "image is null";
        }

        if(histo.isNull())
        {
            qDebug() << "histo is null";
        }
        if (detectorThread.getCameraMode() == DetectorThread::CameraMode::Started && !image.isNull() && !histo.isNull())
        {
            this->image = image;
            this->histo = histo;
            emit signalNewFrameReady();
        }

    }  catch (std::exception &e) {
        Log("error in slot set new frame" + std::string(e.what()));
        emit signalError(QString::fromUtf8("آشکارساز با خطا مواجه شده است"));
    }
}

void RealtimeImageProvider::slotDeviceError(int errCode, QString errMessage)
{
    // we only emit signal to ui
    if(errCode == BASLER_ERROR_LOGICAL)
    {
        emit signalError(QString::fromUtf8("خطای منطقی دسترسی به دوربین"));
    }
    else if(errCode == BASLER_ERROR_ACCESS)
    {
        emit signalError(QString::fromUtf8("دسترسی به آشکارساز امکان پذیر نمی باشد"));
    }
    else if(errCode == BASLER_ERROR_RUNTIME)
    {
        emit signalError(QString::fromUtf8("آشکار ساز در زمان اجرا با خطا مواجه شده است"));
    }
    else if(errCode == BASLER_ERROR_GENERIC)
    {
        emit signalError(QString::fromUtf8("اتصال آشکار ساز با خطا مواجه شده است"));
    }
    else if(errCode == BASLER_ERROR_EXCEPTION)
    {
        emit signalError(QString::fromUtf8("آشکارساز با خطا مواجه شده است"));
    }
}

int RealtimeImageProvider::getCameraMode()
{
    return detectorThread.getCameraMode();
}

float RealtimeImageProvider::getScaleHeight()
{
    return detectorThread.getScaleHeight();
}

float RealtimeImageProvider::getScaleWidth()
{
    return detectorThread.getScaleWidth();
}
