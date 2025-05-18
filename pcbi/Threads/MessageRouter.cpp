#include "pcbi/Threads/MessageRouter.h"
#include <sys/types.h>
#include <arpa/inet.h>
#include <unistd.h>
#include<QVariantList>
#include<QDebug>
#include "config.h"
#include "pcbi/Database/DatabaseHandler.h"

#define bit(n) 1<<(n-1)
void MessageRouter::Log(std::string s)
{
#if defined DEBUG_MSGROUTER || defined DEBUG
    std::cout << "LOG: message router :" << s.c_str() << std::endl;
#endif
}

bool MessageRouter::IsInVector(std::vector<std::string> vector, std::string item)
{
    return std::find(vector.begin(), vector.end(), item) != vector.end() ;
}


MessageRouter::MessageRouter()
{
    auto databaseHandler = std::make_unique<DatabaseHandler>() ;
    QVariant Plugins = databaseHandler->getPlugins();
    if(Plugins!=-1){
        Json::Reader reader;
        Json::Value root;
        reader.parse((Plugins.toString()).toStdString(), root, true);
        setCcuVersion(root["Plug"].asString() == "MiniCt" ? 3 : CCU_Version) ;
    }
    else setCcuVersion(CCU_Version) ;
}

void MessageRouter::Initialize()
{
    struct sockaddr_in servaddr;

    // creating socket file descriptor
    if((sockfd = socket(AF_INET, SOCK_DGRAM, 0)) < 0) {
        Log("socket creating failed");
    }

    memset(&servaddr, 0, sizeof(servaddr));

    // Filling server information
    servaddr.sin_family = AF_INET; // ipv4
    servaddr.sin_addr.s_addr = INADDR_ANY; // 0.0.0.0/*INADDR_ANY*/
    servaddr.sin_port = htons(UDP_PORT);

    // Bind the socket with the server address
    if (bind(sockfd, (const struct sockaddr*)&servaddr, sizeof(servaddr)) < 0)
    {
        Log("bind failed");
    }
}

void MessageRouter::Listen()
{
    sockaddr_in cliaddr;
    char buffer[MAXLINE];


    memset(&cliaddr, 0, sizeof(cliaddr));

    socklen_t len, n;
    len = sizeof(cliaddr);  //len is value/result

    while(true)
    {
        // listen to recieve udp messages
        n = recvfrom(sockfd, (char *) buffer, MAXLINE, MSG_WAITALL, (struct sockaddr *)&cliaddr, &len);

        buffer[n] = '\0';
        HandleMessage(buffer);

        Log("ClientUDP Sent: " + std::string(buffer));

        // send successfull recieved message to client
        sendto(sockfd, "recieved", 8, MSG_CONFIRM, (const struct sockaddr *) &cliaddr, len);

        //Log("Hello message sent");
    }
}


bool MessageRouter::fillMap(Json::Value jsonArray, QKeyValue &res)
{
    if(!jsonArray.isArray())
    {
        Log("fill map cannot accept non array value");
        return false;
    }

    // clear the map
    res.clear();

    // iterate over the json array and add to result map
    for(uint i = 0; i < jsonArray.size(); ++i)
    {
        QString key = QString(jsonArray[i]["key"].asCString());
        QString value = QString(jsonArray[i]["value"].asCString());
        res.insert(key, value);
    }

    return true;
}

void MessageRouter::setCcuVersion(const int newCcuVersion)
{
    ccuVersion = newCcuVersion;
}


void MessageRouter::HandleMessage(const char *msg)
{
    Log("Handle Message: " + std::string(msg));
    // parse msg to json object
    Json::Reader reader;
    Json::Value root;

    reader.parse(std::string(msg), root, true);
    auto type = root["type"].asString();
    auto format = root["format"].asString();
    auto subFormat = root["subFormat"].asString();


    // check the type and emit appropraite signal
    if(type == "ccu")
    {
        if (format == "GENERAL")
        {
            auto general = root["message"];
            if (subFormat == "Motor") {
                auto status = general["statusMessages"] ;
                std::vector<std::string> statusVector ;
                 for (auto element : status) {
                    statusVector.push_back(element.get("key" , "").asString()) ;
                }
                 auto motorName = general["motorType"].asString() ;
                 this -> CCUMotorMessages[motorName].SetPoint = general["setPoint"].asDouble() ;
                 this -> CCUMotorMessages[motorName].CurrentLocation = general["currentLocation"].asDouble() ;
                 this -> CCUMotorMessages[motorName].UpperBound = general["upperBound"].asDouble() ;
                 this -> CCUMotorMessages[motorName].LowerBound = general["lowerBound"].asDouble() ;
                 this -> CCUMotorMessages[motorName].Status = general["status"].asDouble() ;
                 this -> CCUMotorMessages[motorName].Sys_Status = general["sys_Status"].asDouble() ;
                 this -> CCUMotorMessages[motorName].StatusMessages = statusVector ;
                 if (IsInVector(this -> CCUMotorMessages[motorName].StatusMessages , "Sys_MTR_Initialized") || this -> CCUMotorMessages[motorName].SetPoint == this -> CCUMotorMessages[motorName].CurrentLocation) {
                     emit CCU_MOVEFINISH("",QString::fromStdString(motorName),"", this -> CCUMotorMessages[motorName].CurrentLocation );
                 }


            } else if (subFormat == "System") {
                auto sysStatus = general["sysStatusMessages"] ;
                std::vector<std::string> sysStatusVector ;
                for (auto element : sysStatus) {
                    sysStatusVector.push_back(element.get("key" , "").asString()) ;
                }
                if (this -> ccuVersion == 3) {
                    if (IsInVector(sysStatusVector , "Sys_Door_Locked") || IsInVector(sysStatusVector , "Sys_Door_Close")/* last tern for P102t*/){
                        emit CCU_DOOR("",false,false,false,true,false);
                    } else if (IsInVector(sysStatusVector , "Sys_Door_Open") || IsInVector(sysStatusVector , "Sys_Intrlck_Open")/* last tern for P102t*/){
                        emit CCU_DOOR("",false,false,true,false,false);
                    }
                } else {
                    if (!IsInVector(sysStatusVector , "SW_Interlock_Open")){
                        emit CCU_DOOR("",false,false,false,true,false);
                    } else {
                        emit CCU_DOOR("",false,false,true,false,false);
                    }
                }
                if (IsInVector(sysStatusVector , "Sys_Back_Door_Open")) {
                    emit CCU_BACK_DOOR("",true);
                } else {
                    emit CCU_BACK_DOOR("",false);
                }
                if ((IsInVector(sysStatusVector , "Sys_EStop_Active")) && (IsInVector(sysStatusVector , "Sys_EStop_Pressd"))) {
                    emit CCU_EMS("",true);
                } else if (IsInVector(sysStatusVector , "Sys_EStop_Pressd")) {
                    emit CCU_EMS("",false);
                }
            }
        }

        // check format structure
        if (format == "NEW_ORDER")
        {
            // get the message object
            auto newOrder = root["message"];

            // extract fields
            auto new_order_type = newOrder["type"].asString();

            // emit signal
            emit CCU_NEWORDER(QString(new_order_type.c_str()));
        }
        else if(format == "MOVE_FINISH")
        {
            // get the message object
            auto moveFinish = root["message"];

            // extract fields
            auto move_finish_type = moveFinish["type"].asString();
            auto move_finish_kind = moveFinish["kind"].asString();
            auto move_finish_sign = moveFinish["sign"].asString();
            auto move_finish_situation = moveFinish["situation"].asDouble();

            // emit signal
            emit CCU_MOVEFINISH(QString(move_finish_type.c_str()),
                                QString(move_finish_kind.c_str()),
                                QString(move_finish_sign.c_str()),
                                move_finish_situation);
        }
        else if(format == "OUT_RANGE")
        {
            // get the message object
            auto outRange = root["message"];

            // extract fields
            auto out_range_type = outRange["type"].asString();
            auto out_range_kind = outRange["kind"].asString();
            auto out_range_upper_bound = outRange["upperBound"].asInt();
            auto out_range_lower_bound = outRange["lowerBound"].asInt();

            // emit signal
            emit CCU_OUTRANGE(QString(out_range_type.c_str()),
                              QString(out_range_kind.c_str()),
                              out_range_upper_bound,
                              out_range_lower_bound);

        }
        else if(format == "DOOR")
        {
            // get the message object
            auto door = root["message"];

            // extract fields
            auto door_type = door["type"].asString();
            auto door_sit_door_to_open = door["sit"]["doorToOpen"].asBool();
            auto door_sit_door_to_close = door["sit"]["doorToClose"].asBool();
            auto door_sit_door_open = door["sit"]["doorOpen"].asBool();
            auto door_sit_door_close = door["sit"]["doorClose"].asBool();
            auto door_sit_door_neither = door["sit"]["doorNeither"].asBool();

            // emit signal
            emit CCU_DOOR(QString(door_type.c_str()),
                          door_sit_door_to_open,
                          door_sit_door_to_close,
                          door_sit_door_open,
                          door_sit_door_close,
                          door_sit_door_neither);
        }
    }
    else if (type == "gcu")
    {
        //Log("gcu message recieved");

        // check format structure
        if (format == "GENERAL")
        {
            // get the message object
            auto newMessage= root["message"];

            // extract fields
            // AMF
            auto voltagePlus = newMessage["voltagePlus"].asDouble();
            auto voltageMinus = newMessage["voltageMinus"].asDouble();
            auto voltageTotal = newMessage["voltageTotal"].asDouble();
            auto voltageSetPoint = newMessage["voltageSetPoint"].asDouble();
            auto voltageMax = newMessage["voltageMax"].asDouble();
            auto dutyCicle = newMessage["dutyCicle"].asDouble();
            auto current = newMessage["current"].asDouble();
            auto currentSetPoint = newMessage["currentSetPoint"].asDouble();
            auto currentMax = newMessage["currentMax"].asDouble();
            auto dutyCicleFilament = newMessage["dutyCicleFilament"].asDouble();
            auto oilTemprature = newMessage["oilTemprature"].asDouble();
            auto mosfetTemprature = newMessage["mosfetTemprature"].asDouble();
            auto sourceType = newMessage["sourceType"].asString() ;

            // UNICOMP
            auto warmUpProgress = newMessage["warmUpProgress"].asDouble() ;
            auto warmReminingTime = newMessage["warmReminingTime"].asDouble() ;



            // handle status and error and filling their map
            // General
            auto status = newMessage["status"].asUInt();
            auto error = newMessage["error"].asUInt();

            std::stringstream statusMessagesStream, errorMessagesStream;
            statusMessagesStream << newMessage["statusMessages"];
            errorMessagesStream << newMessage["errorMessages"];


            // emit signal
            emit GCU_GENERAL(status,
                             QString(statusMessagesStream.str().c_str()),
                             voltagePlus,
                             voltageMinus,
                             voltageTotal,
                             voltageSetPoint,
                             voltageMax,
                             dutyCicle,
                             current,
                             currentSetPoint,
                             currentMax,
                             dutyCicleFilament,
                             oilTemprature,
                             mosfetTemprature,
                             QString(sourceType.c_str()) ,
                             warmUpProgress ,
                             warmReminingTime ,
                             error,
                             QString(errorMessagesStream.str().c_str())
                             );
        }
    }

    else if (type == "dev_comm"){

        //        std::string nameOfDeviceAndPartition;;
        Log("updater message recieved");

        if(format == "DEVICE_DETTACHED" || format == "DEVICE_ATTACHED" || format == "INFO_UPDATE")
        {
            auto message = root["message"];

            auto devicename = message["name"].asString();
            qDebug()<<devicename.c_str();
            auto halname = message["halname"].asString();
            auto vendor = message["vendor"].asString();
            auto model = message["model"].asString();
            auto serial = message["serial"].asString();

            for(int i = 0; i < (int)message["partitions"].size(); i++)
            {

                auto dev_part = message["partitions"][i];
                auto name = dev_part["name"].asString();
                auto path = dev_part["path"].asString();
                auto free = dev_part["free"].asString(); // string in gigabytes
                auto used = dev_part["used"].asString();
                auto label = dev_part["label"].asString();
                auto fsmode = dev_part["fsmode"].asString();
                auto mount_point = dev_part["mount_point"].asString();
                auto has_update = dev_part["hasupdate"].asBool();
                auto update_path = dev_part["updatefilepath"].asString();

                Log("has updatefilepath chasbide:"+ update_path);

                if(format == "DEVICE_ATTACHED")
                {
                    Log("unknown message type:" + type);
                    emit DEVICE_ATTACHED(QString(devicename.c_str()), QString( halname.c_str()) ,QString( vendor.c_str() ),QString( model.c_str()) ,QString( serial.c_str()), QString(name.c_str()) , QString( path.c_str())  ,  QString( free.c_str()) , QString(  used.c_str()), QString(  label.c_str()), QString(  fsmode.c_str()) , QString (mount_point.c_str())  , has_update , QString( update_path.c_str() ));

                }
                if(format == "DEVICE_DETTACHED")
                {
                    Log("unknown message type:" + type);
                    emit DEVICE_DETTACHED(QString(devicename.c_str()) , QString(vendor.c_str()), QString(serial.c_str()));
                }
            }


            if(format == "INFO_UPDATE")
            {
                Log("unknown message type:" + type);
                emit INFO_UPDATE(QString(devicename.c_str()));
            }

        }
    }
    else if (type == "keyboardListener")
    {
        auto message = root["message"];

        auto key = message["key"].asString();
        auto status = message["status"].asString();

        emit KEYBOARD(key.c_str(),status.c_str());

    }

    else {
        Log("unknown message type:" + type);
    }
}

void MessageRouter::run()
{
    while(true)
    {
        usleep(1000000);
        Initialize();
        Listen();
    }
}

