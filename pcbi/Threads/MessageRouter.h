#ifndef THREADS_MESSAGE_ROUTER_H
#define THREADS_MESSAGE_ROUTER_H

#define UDP_PORT 4001
#define MAXLINE 2048

/* ---------------------------------------------------------------------
 * Ali Khaledi Pour @ 2022-08-01
 *
 * MessageRouter is responsible for recieving messages from udp server socket
 * and route them to according service handler by emmiting signal
 * we use a thread that listen on a specific port and parse recieved message and emit appropriate signal(CCU, GCU, ...)
 * ---------------------------------------------------------------------
 */

#include <netinet/in.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/socket.h>
#include <iostream>
#include <QThread>
#include <fmt/core.h>
#include <jsoncpp/json/json.h>

#include "pcbi/Core/QKeyValue.h"
#include"config.h"



class MessageRouter : public QThread {
    Q_OBJECT

public:
    MessageRouter();

    void run();

    struct KeyValue{
        std::string Key ;
        std::string Value ;
    };

    struct CCUMotor{
        int SetPoint;
        int CurrentLocation;
        int UpperBound;
        int LowerBound;
        uint Status;
        uint Sys_Status;
        std::vector<std::string> StatusMessages ;
    };

    struct CCUSystem{
        std::vector<KeyValue> Sys_StatusMessages ;
    };

    std::map<std::string, CCUMotor> CCUMotorMessages ;


private:
    void Initialize();   /* QVariantList qvarList;*/
    void Listen();
    void HandleMessage(const char *);

    void Log(std::string);

    bool IsInVector(std::vector<std::string> vector,std::string item)  ;


private:
    int sockfd;

    // return a map that is filled by status or error json array(for gcu messages)
    bool fillMap(Json::Value jsonArray, QKeyValue &res);

    void setCcuVersion(const int newCcuVersion);
    int ccuVersion = CCU_Version;


signals:
    Q_SIGNAL void CCU_NEWORDER(QString type);
    Q_SIGNAL void CCU_MOVEFINISH(QString type, QString kind, QString sign, double situation);
    Q_SIGNAL void CCU_OUTRANGE(QString type, QString kind, int upperBound, int lowerBound);
    Q_SIGNAL void CCU_DOOR(QString type, bool doorToOpen, bool doorToClose, bool doorOpen, bool doorClose, bool doorNeither);
    Q_SIGNAL void CCU_EMS(QString type, bool pressed);
    Q_SIGNAL void CCU_BACK_DOOR(QString type, bool doorOpen);
    Q_SIGNAL void GCU_GENERAL(uint, QString, double, double, double, double, double, double, double, double, double, double, double, double , QString , double, double , uint, QString);
/*

public:

    struct Partition{
        std::string Name;
        std::string Path;
        std::string Free;
        std::string Used;
        std::string MountPoint;
        bool hasUpdate;
        std::string Updatepath;
    };
    struct Device{
        std::string Name;
        std::string Halname;
        std::string Vendor;
        std::vector<Partition> Partitions;
    };


*/

    Q_SIGNAL void DEVICE_ATTACHED(QString deviceName,QString deviceHalname , QString deviceVendor, QString deviceModel ,QString deviceSerial , QString name,QString path,QString Free,QString  Used,QString label,QString  fsmode,QString MountPoint,bool hasupdate,QString updatePath);
    Q_SIGNAL void DEVICE_DETTACHED(QString name , QString vendor , QString serial);
    Q_SIGNAL void INFO_UPDATE(QString message);
    Q_SIGNAL void KEYBOARD(QString key , QString status);

};

#endif // THREADS_MESSAGE_ROUTER_H
