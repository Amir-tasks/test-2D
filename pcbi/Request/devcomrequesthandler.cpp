#include "devcomrequesthandler.h"

DevComRequestHandler::DevComRequestHandler(const std::string &url, int port) : RequestHandler(url, port)
{

}

DevComRequestHandler::DevComRequestHandler(int port) : RequestHandler("http://localhost", port)
{

}
void DevComRequestHandler::Log(std::string msg)
{
#if defined DEBUG_DEVCOMM || defined DEBUG
    std::cout << "Dev Com Request Handler log: " << msg << std::endl;
#endif
}

bool DevComRequestHandler::getAllDevices(){

    return CallApi("devices");
}

bool DevComRequestHandler::doUpdate(std::string device_serial,std::string device_partition ){
    return CallApi("update/start/" + device_serial + "/"+ device_partition );
}
