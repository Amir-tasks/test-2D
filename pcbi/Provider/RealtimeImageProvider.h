#ifndef REALTIMEIMAGEPROVIDER_H
#define REALTIMEIMAGEPROVIDER_H

#include <QObject>
#include <QImage>
#include <QQuickImageProvider>

#include "pcbi/System/File.h"
#include "pcbi/Threads/DetectorThread.h"
#include "pcbi/ImageProcessing.h"
#include "config.h"


class RealtimeImageProvider : public QObject, public QQuickImageProvider
{
    Q_OBJECT
public:
    RealtimeImageProvider(const std::string &rootProject, const std::string &originalExtension, const std::string &thumbnailExtension);
    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize);

    /*
     * id         | bigint
     * voltage    | integer                  |           | not null |
     * current    | integer                  |           | not null |
     * exposure   | integer                  |           | not null |
     * gamma      | integer                  |           | not null |
     * orderx     | integer                  |           | not null |
     * ordery     | integer                  |           | not null |
     * filename   | character varying(50)    |           | not null |
     * created_at | timestamp with time zone |           | not null | CURRENT_TIMESTAMP
     * is_edit    | boolean                  |           | not null |
     * project_id | bigint
     *
     */

    // basic operations
    Q_INVOKABLE void startCamera();
    Q_INVOKABLE void stopCamera();

    // setter functions
    Q_INVOKABLE void setGain(float g);
    Q_INVOKABLE void setExposure(float e);

    // getter functions
    Q_INVOKABLE int getExposure();
    Q_INVOKABLE int getGain();
    Q_INVOKABLE float getTemprature();


    // quick pre process image
    Q_INVOKABLE void setHistogramEqualization(bool enable);
    Q_INVOKABLE void setInvert(bool enable);
    Q_INVOKABLE void setSharpening(bool enable);
    Q_INVOKABLE bool getInvert();


    Q_INVOKABLE void setMTX(double fx,double c1r2,double cx,double c2r1,double fy,double cy,double c3r1,double c3r2,double c3r3);
    Q_INVOKABLE void setK(double k1,double k2,double k3,double p1);
    Q_INVOKABLE void setCrop(int topLeftX , int topLeftY , int bottomRightX ,int bottomRightY);
    Q_INVOKABLE int  getCropTopLeftX();
    Q_INVOKABLE int  getCropTopLeftY();
    Q_INVOKABLE int  getCropBottomRightX();
    Q_INVOKABLE int  getCropBottomRightY();


    Q_INVOKABLE bool setNormalization(bool enable, int projectId);
    Q_INVOKABLE void setMedianImage(int median);

    // gain & offset functions
    Q_INVOKABLE int captureGain(int projectId);
    Q_INVOKABLE int captureOffset(int projectId);

    Q_INVOKABLE void addNewImage(int projectImageId);


    Q_INVOKABLE QString captureNormal(int projectId);
    Q_INVOKABLE void captureAverage(int projectId , int count , int exposureTime);
    Q_INVOKABLE void setLevel(int minValue, float gamma, int maxValue);

    Q_INVOKABLE int getCameraMode();

    Q_INVOKABLE float getScaleHeight();
    Q_INVOKABLE float getScaleWidth();

    Q_INVOKABLE void enableCrop(bool value);
    Q_INVOKABLE void enablePespective(bool value);
    Q_INVOKABLE void enableDistortion(bool value);

    Q_INVOKABLE void setCalibrationMode(bool value);
    Q_INVOKABLE void setCalibrationBgImageSize(int width , int height);

    Q_INVOKABLE void initializeAll();

    Q_INVOKABLE void setflip(bool horiz,bool vert);
    Q_INVOKABLE void setrotation(int rotation);

    Q_INVOKABLE int getrotation();

    //ha
    Q_INVOKABLE int getDetectorType() ;
    Q_INVOKABLE void setDetectorBinning(const int binning) ;
    Q_INVOKABLE void averageImagingCancle(bool averageImaging) ;
    Q_INVOKABLE void setContrast(int contrast) ;

public slots:
    void slotSetNewFrame(const QImage &, const QImage &);
    void slotDeviceError(int errCode, QString errMessage);
    void slotSaveAverage(int projectId , int count , int exposureTime);
    void slotRemindingAverage(int count);

signals:
    // signals for realtime images
    Q_SIGNAL void signalNewFrameReady();
    Q_SIGNAL void signalNewMatrixFrameReady();
    Q_SIGNAL void signalAverageImagingEnd(QString fileName);
    Q_SIGNAL void signalAverageImagingProcces(int count);

    // signals for new captured image
    Q_SIGNAL void signalNewNormalCapture(int projectImageId);

    // signals for instructs
    Q_SIGNAL void signalSetExposure(float);
    Q_SIGNAL void signalStart();
    Q_SIGNAL void signalStop();
    Q_SIGNAL void signalError(QString);

private:
    File file;
    QImage image, histo, thumbMatrix;

    std::string RootProject, OriginalExtension, ThumbnailExtension;


    DetectorThread detectorThread;

    void Log(std::string s);
    QImage getBlackImage();

};


#endif // REALTIMEIMAGEPROVIDER_H
