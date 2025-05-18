#ifndef THREADS_BASLERTHREAD_H
#define THREADS_BASLERTHREAD_H

/* ---------------------------------------------------------------------
 * Ali Khaledi Pour @ 2022-07-15
 *
 * DetectorThread is responsible for communication between operation system
 * and Detector device. we use pylon package to connect to Detector device with usb3 cable.
 * we use a thread to connect to device and implement some functions to handle communications
 * between software and device(startCamera, stopCamera, ...)
 *
 * ---------------------------------------------------------------------
 */


#include <QObject>
#include <QImage>
#include <QThread>
#include <QString>

#include <QDebug>

#include <opencv2/opencv.hpp>
#include <pylon/PylonIncludes.h>

#include <boost/gil.hpp>
#include <boost/mpl/vector.hpp>
#include <boost/mpl/vector_c.hpp>

#include <cstdint>


#include <memory>
#include <mutex>

#include "pcbi/ImageProcessing.h"
#include "pcbi/Provider/ImageProcessingProvider.h"

#include "pcbi/Database/DatabaseHandler.h"
#include "pcbi/armanclass.h"

#include "config.h"



// declare errors of detector device
#define BASLER_ERROR_LOGICAL    -1
#define BASLER_ERROR_ACCESS     -2
#define BASLER_ERROR_RUNTIME    -3
#define BASLER_ERROR_GENERIC    -4
#define BASLER_ERROR_EXCEPTION  -5

class DetectorThread : public QThread {
    Q_OBJECT

public:
    // don't change the value of enums, because we use these in qml code
    enum CameraMode {
        Stopped = 0,
        Started = 1,
    };

    enum DetectorType {
        USB = 0,
        RJ45 = 1,
    };

    DetectorThread();

    void run();

    void initialize_camera();

    Q_INVOKABLE void startCamera();
    Q_INVOKABLE void stopCamera();

    // conifg camera
    void config_camera_p(GenApi::INodeMap &nodeMap, float exposure, float gain) ;

    // setter functions
    void setGain(float g);
    void setExposure(float e);
    void setLevel(int minValue, float gamma, int maxValue);
    void setDetectorSize( uint32_t detectorWidth , uint32_t detectorHeight );

    // getter functions
    float getExposure();
    float getGain();
    float getTemprature();
    cv::Mat getImage();
    float getScaleWidth();
    float getScaleHeight();
    int  getCropTopLeftX();
    int  getCropTopLeftY();
    int  getCropBottomRightX();
    int  getCropBottomRightY();
    int  getRotation();

    void updateScale();


    // quick pre process image
    void setHistogramEqualization(bool enable);
    void setInvert(bool enable);
    void setSharpening(bool enable);
    bool getInvert();

    void setNormalization(bool enable);
    void setGainOffset(const cv::Mat& gain, const cv::Mat& offset);
    void setMedianImage(int m);

    void setMTX(cv::Mat_<double> mtx);
    void setMTXBySphericalmatCalibrationStruct(std::shared_ptr<SphericalmatCalibration> spherMatCal );

    void setK(cv::Mat_<double> K);
    void setKByDistortionCoefCalibrationStruct(std::shared_ptr<DistortionCoefCalibration> distCoefCal );

    void setCrop(cv::Point topLeft , cv::Point bottomRight);
    void setCropByCropRegionCalibrationStruct(std::shared_ptr<CropRegionCalibration> cropRegCal );

    void enableCrop(bool value);
    void enablePespective(bool value);

    void enableDistortion(bool value);

    void setCalibrationMode(bool value);

    void setCalibrationBgImageSize(uint32_t width , uint32_t height);

    void setRotateFlipCalibrationStruct(std::shared_ptr<RotationFlipCalibration> rotateflipCal);
    std::shared_ptr<RotationFlipCalibration> getRotationflipCalibrationRAW(int cameratype);

    CameraMode getCameraMode();

    void setflipcode(int flipcode);
    void setRotation(int rotation);

    //ha
    void setDetectorTypeCalibrationStruct(std::shared_ptr<DetectorTypeCalibration> detectorTypeCal );
    int getDetectorType() const;
    int detectorTypeLoader() ;



    void setTmpDirectory(const std::string &newTmpDirectory);


    void setBinning(int newBinning);
    void setAverageImaging(bool newAverageImaging);
    void setAverageImagingCount(int newAverageImagingCount);
    void setAverageImagingExposure(int newAverageImagingExposure);
    cv::Mat getOpenCvAverageImage();
    void setAverageImagingProjectId(int newAverageImagingProjectId);
    void setAverageImagingCancle(bool newAverageImagingCancle);

    void setContrast(int newContrast);


public slots:
    //    void slotSetExposure(float exposure);
    //    void slotSetGamma(float gamma);

signals :
    Q_SIGNAL void signalResultBody(const QImage &image, const QImage &histo);
    Q_SIGNAL void signalDeviceError(int errCode, QString errMessage);
    Q_SIGNAL void signalAverageImagingEnd(int projectId , int count , int exposureTime);
    Q_SIGNAL void signalAverageImagingProcces(int count);


private:
    Pylon::CImageFormatConverter formatConverter;
    std::shared_ptr<Pylon::CInstantCamera> camera = nullptr;
    cv::Mat openCvImage;
    cv::Mat openCvAverageImage;
    cv::Mat bgHisto;

    uint32_t detectorWidth , detectorHeight;

    float exposure = 200000.0;
    float gain = 1.0;

    int levelMin = 0, levelMax = 65535;
    float levelGamma = 1.0;
    double temprature = 0;

    // quick pre process variables
    bool HistoEqualEnable = false;

    bool InvertEnable = false;

    bool SharpeningEnable = false;

    // normalization variables
    bool NormalizeEnable = false;
    cv::Mat GainImage, OffsetImage;

    // median variables
    int MedianImage = 1;

    std::mutex mx;

    volatile CameraMode cameraMode = CameraMode::Stopped;

    //distortion variables
    cv::Mat_<double> mtx,k;

    //crop variables
    bool cropEnabled ;
    cv::Point topLeft , bottomRight;

    //perspective variables
    bool perpectiveRemoveEnabled;

    //distortion variables
    bool distortionRemoveEnabled;

    //calibration mode
    bool calibrationModeEnabled;
    float scaleWidth , scaleHeight;
    uint32_t calibrationBgImageWidth , calibrationBgImageHeight;

    int flipcode;
    int rotation;

    // detector type
    int detectorType = 0 ;

    // path of raw image
    std::string tmpDirectory ;

    int bitDepth ;

    int binning = 2 ;

    bool averageImaging = false ;
    bool averageImagingCancle = false ;
    int averageImagingCount = 0 ;
    int averageImagingRemind = 0 ;
    int averageImagingExposure = 0 ;
    int averageImagingProjectId  = 0 ;

    int contrast = 1 ;

};



#endif // THREADS_BASLERTHREAD_H
