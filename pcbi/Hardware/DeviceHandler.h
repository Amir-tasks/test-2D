#ifndef DEVICE_HANDLER_H
#define DEVICE_HANDLER_H

#include <QObject>
#include <stdio.h>
#include <iostream>
#include<QVariantList>
#include<QDebug>
#include <fmt/core.h>
#include <regex>
#include <utility>
#include<QVariant>
#include<QString>
#include "pcbi/Request/devcomrequesthandler.h"

class DeviceHandler : public QObject {
    Q_OBJECT

public:

    struct Partition{
        // device properties
        std::string DeviceName;
        std::string DeviceHalname;
        std::string DeviceVendor;
        std::string DeviceModel;
        std::string DeviceSerial;

        // partition properties
        std::string Name;
        std::string Path;
        std::string Free;
        std::string Used;
        std::string Label;
        std::string Fsmode;
        std::string MountPoint;


        // if partition has update files we use these properties
        bool HasUpdate;
        std::string Updatepath;
    };



    DeviceHandler();
    Q_INVOKABLE QVariantList getAllDevices ();
    Q_INVOKABLE QVariantList getUpdateDevices ();
    Q_INVOKABLE bool doUpdate (QString device_serial, QString device_partition);

public slots:
    void SLOT_DETTACHED(QString,QString , QString);
    void SLOT_ATTACHED(QString , QString ,QString , QString , QString , QString , QString  , QString  , QString  , QString ,QString ,QString, bool  , QString );
    void SLOT_INFO_UPDATE(QString);
    void SLOT_KEYBOARD(QString,QString);




signals:
    Q_SIGNAL void signalUpdate(QString type, QString message);
    Q_SIGNAL void signalAttachedDevice(QString type, QString message);
    Q_SIGNAL void signalDetachedDevice(QString type, QString message);
    Q_SIGNAL void signalMoveByArrowKeys(QString axis , bool direction, QString command);
    Q_SIGNAL void signalCaptureImageByKeys() ;
    Q_SIGNAL void signalDetectorByKeys(bool detectorCommand) ;
    Q_SIGNAL void signalSourceByKeys(bool sourceCommand) ;
private:
    std::unique_ptr<DevComRequestHandler> devComRequestHandler;
    std::vector<Partition>allPartitions;
    std::vector<Partition> updatePartitions;


    void Log(std::string);
    bool HasUpdate(Partition p);

    // update device
    void addToUpdateList(Partition d);
    void removeFromUpdateList (std::string deviceName , std::string deviceVendor);

    // all device
    void addToPartitionList(Partition d);
    void removeFromPartitionList (std::string deviceName , std::string deviceVendor,std::string deviceSerial );

    DeviceHandler::Partition createPartition(
            // device properties
            std::string deviceName,
            std::string deviceHalname,
            std::string deviceVendor,
            std::string deviceModel,
            std::string deviceSerial,
            // partition properties
            std::string name,
            std::string path,
            std::string free,
            std::string used,
            std::string label,
            std::string fsmode,
            std::string mountPoint,
            bool hasUpdate,
            std::string updatePath);
};

#endif // DEVICE_HANDLER_H
