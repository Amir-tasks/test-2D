#ifndef PROVIDER_VISIBLE_IMAGE_PROVIDER_H
#define PROVIDER_VISIBLE_IMAGE_PROVIDER_H

#include <QObject>
#include <QImage>
#include <QQuickImageProvider>
#include <iostream>


#include "pcbi/Threads/IPCameraThread.h"
#include "pcbi/System/File.h"
#include "config.h"


using namespace std;
class VisibleImageProvider : public QObject, public QQuickImageProvider
{
    Q_OBJECT
public:
    VisibleImageProvider(const std::string &uri , const std::string &rootProject, const std::string &originalExtension, const std::string &thumbnailExtension);

    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize);

    // basic operations
    Q_INVOKABLE void startCamera();
    Q_INVOKABLE void stopCamera();
    Q_INVOKABLE bool setCameraUri(QString uri);
    Q_INVOKABLE void captureTable();

    //ha
    Q_INVOKABLE QString captureVisiable(const int projectId = 0 , bool calibration = true) ;
    Q_INVOKABLE void setrotation(int rotation);
    Q_INVOKABLE void setflip(bool horiz,bool vert);

    Q_INVOKABLE int getrotation();

public slots:
    void slotSetNewFrame(const QImage&);

signals:
    // signals for realtime visible images
    Q_SIGNAL void signalNewFrameReady();
    Q_SIGNAL void signalNewTableReady();
    Q_SIGNAL void signalNewUndistoredFramReady();
    //ha
    Q_SIGNAL void signalVisibleImageStored() ;
    Q_SIGNAL void signalVisibleImageNotStored() ;

private:
    QImage image, tableImage , undistoredImage;

    IPCameraThread  ipCameraThread;

    std::string RootProject, OriginalExtension, ThumbnailExtension;
    File file;

    std::string rootProjectPath = (QString(std::getenv("HOME")+QString("/")+QString(ROOT_PROJECT)+QString("/"))).toStdString();


    void Log(std::string s);
    QImage getBlackImage();
};




#endif // PROVIDER_VISIBLE_IMAGE_PROVIDER_H
