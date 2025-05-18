#ifndef DEVCOMREQUESTHANDLER_H
#define DEVCOMREQUESTHANDLER_H
#include "pcbi/Request/RequestHandler.h"
#include"config.h"

class DevComRequestHandler :public RequestHandler
{
public:
    DevComRequestHandler(const std::string &url, int port);
    DevComRequestHandler(int port);


        void Log(std::string);
        bool getAllDevices ();
        bool doUpdate(std::string device_serial,std::string device_partition );


};

#endif // DEVCOMREQUESTHANDLER_H
