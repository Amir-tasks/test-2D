#ifndef THREADS_IPCAMERAHREAD_H
#define THREADS_IPCAMERAHREAD_H

/* ---------------------------------------------------------------------
 * Ali Khaledi Pour @ 2022-08-6
 *
 * IPCamera is responsible for communication between operation system
 * and visible ip camera device. we use opencv package to connect to IP Camera device with network cable.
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
#include <cstdint>
#include <memory>
#include <mutex>
#include <opencv2/opencv.hpp>

#include "pcbi/ImageProcessing.h"
#include "pcbi/Database/DatabaseHandler.h"
#include "config.h"




class IPCameraThread : public QThread {
    Q_OBJECT

public:
    enum CameraMode {
        Stopped = 0,
        Started = 1,
    };


    IPCameraThread(const std::string &uri);

    void run();


    void startCamera();
    void stopCamera();
    void captureTable();
    bool setUri(std::string uri);
    //ha
    void setMTXBySphericalmatVisibleCalibrationStruct(std::shared_ptr<SphericalmatVisibleCalibration> spherMatVisCal );
    void setKByDistortionCoefVisibleCalibrationStruct(std::shared_ptr<DistortionCoefVisibleCalibration> distCoefVisCal );
    void setRoiRegionByPerspectiveVisibleCalibrationStruct(std::shared_ptr<PerspectiveVisibleCalibration> presVisCal );
    void setCropRegionByCropRegionVisibleCalibrationStruct(std::shared_ptr<CropRegionVisibleCalibration> crpRegVisCal );
    void setflipcode(int flipcode);
    void setRotation(int rotation);
    int  getRotation();

    CameraMode getCameraMode();
    cv::Mat getTableImage();

    //ha
    cv::Mat getUnDistoredImagesImage();
    const cv::Mat &getCvTableImage() const;

    const cv::Mat &getCvImage() const;

    void calculateXCoefDistortion();

    void calculateYCoefDistortion();


signals :
    Q_SIGNAL void signalResultBody(const QImage &image);



private:
    // opencv image that we captured from ip camera
    cv::Mat cvImage;
    // opencv image that we taking after removing distortion
    cv::Mat cvUnDistoredImage;
    // opencv image that we taken after cropping and removing perspective
    cv::Mat cvTableImage;

    cv::VideoCapture cap;

    std::string Uri;
    std::mutex mx;
    volatile CameraMode cameraMode = CameraMode::Stopped;


    void Log(std::string s);

    cv::Mat getBlackImage();

    //prespective variable
    cv::Mat mtx , k ;
    cv::Rect crop_region ;
    std::vector<cv::Point2f> roi_corners;

    //crop variables
    bool cropEnabled ;
    cv::Point topLeft , bottomRight;

    int flipcode;
    int rotation;

    float xCoefDistortion ;
    float yCoefDistortion ;
};


#endif // THREADS_IPCAMERAHREAD_H
