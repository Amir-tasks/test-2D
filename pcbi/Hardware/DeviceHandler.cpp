#include "pcbi/Hardware/DeviceHandler.h"

DeviceHandler::DeviceHandler() : devComRequestHandler(new DevComRequestHandler(5005)){

}
DeviceHandler::Partition DeviceHandler::createPartition(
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
                                                         std::string updatePath){
    DeviceHandler::Partition p;
    // device properties
    p.DeviceName = deviceName;
    p.DeviceVendor = deviceVendor;
    p.DeviceHalname = deviceHalname;
    p.DeviceModel = deviceModel;
    p.DeviceSerial = deviceSerial;

    // partition properties
    p.Name = name;
    p.Path = path;
    p.Free = free;
    p.Used = used;
    p.Label = label;
    p.Fsmode = fsmode;
    p.MountPoint = mountPoint;

    p.HasUpdate = hasUpdate;
    if(p.HasUpdate)
        p.Updatepath = updatePath;

    return p;
}

void DeviceHandler::Log(std::string msg)
{
#if defined DEBUG_DEVCOMM || defined DEBUG
    std::cout << "device handler log: " << msg << std::endl;
#endif
}

bool DeviceHandler::HasUpdate (Partition p){
    return p.HasUpdate;
}

bool DeviceHandler::doUpdate(QString device_serial, QString device_partition)
{
    auto success = devComRequestHandler->doUpdate(device_serial.toStdString(),device_partition.toStdString());

    // if the api request successfully done, just return true
    if(success) {

        return true;
    }
    else
    {
        return false;
    }

}
void DeviceHandler::addToPartitionList (Partition d){
    allPartitions.push_back(d);
}

void DeviceHandler::addToUpdateList (Partition d){
    updatePartitions.push_back(d);
}

void DeviceHandler::removeFromPartitionList(std::string name , std::string vendor , std::string serial ){
    allPartitions.erase(std::remove_if(allPartitions.begin(), allPartitions.end() ,
                                       [&](Partition const d)
                        {
                            return d.DeviceSerial == serial;
                        }), allPartitions.end());
}

void DeviceHandler::removeFromUpdateList(std::string name , std::string vendor){
    updatePartitions.erase(std::remove_if(updatePartitions.begin(), updatePartitions.end() , [&](Partition const d)
                           {
                               return d.Name == name;
                           }), updatePartitions.end());
}

void DeviceHandler::SLOT_ATTACHED(QString deviceName,QString deviceHalname , QString deviceVendor, QString deviceModel ,QString deviceSerial , QString name,QString path,QString Free,QString  Used,QString label,QString  fsmode ,QString MountPoint,bool hasupdate,QString updatePath)
{
    Log("SLOT ATTACHED: " + deviceName.toStdString());

    // create partition struct based on message router signal
    auto partition = createPartition(
                deviceName.toStdString(),
                deviceHalname.toStdString(),
                deviceVendor.toStdString(),
                deviceModel.toStdString(),
                deviceSerial.toStdString(),
                name.toStdString() ,
                path.toStdString() ,
                Free.toStdString() ,
                Used.toStdString() ,
                label.toStdString() ,
                fsmode.toStdString() ,
                MountPoint.toStdString() ,
                hasupdate , updatePath.toStdString());

            Log("Has Update Slot");
            Log(updatePath.toStdString());
            Log(MountPoint.toStdString());

//            Log(std::string(hasupdate));
            std::cout << hasupdate << std::endl;


    // append to list
    addToPartitionList(partition);
    if (partition.HasUpdate){

        addToUpdateList(partition);}

    fmt::print("\n\nsize of vector after attatch: {}\n\n\n", allPartitions.size());

    // emit signal to notify ui
    emit signalUpdate(QString("attach"), QString::fromStdString(deviceName.toStdString()));

    qDebug()<<"Device Attached";
}

void DeviceHandler::SLOT_DETTACHED(QString deviceName , QString deviceVendor, QString deviceSerial)
{
    Log("SLOT DETTACHED: " + deviceName.toStdString());

    removeFromUpdateList(deviceName.toStdString(), deviceVendor.toStdString());
    removeFromPartitionList(deviceName.toStdString(), deviceVendor.toStdString() , deviceSerial.toStdString());


    fmt::print("\n\nsize of vector after detach: {}\n\n\n", allPartitions.size());

    emit signalUpdate(QString("dettach"), QString::fromStdString(deviceName.toStdString()));
    qDebug()<<"Device detached";
}

void DeviceHandler::SLOT_INFO_UPDATE(QString message)
{
    Log("SLOT INFO UPDATE: " + message.toStdString());
    emit signalUpdate(QString("update"), QString::fromStdString(message.toStdString()));
}

void DeviceHandler::SLOT_KEYBOARD(QString key, QString status)
{
    QString axis;
    bool direction = false ;
    QString  command;
    bool sourceCommand = false  ;
    bool detectorCommand = false;
    if( key == "Up"  ) {
        axis = "Y";direction=true;
    }
    else if( key == "Down" ) {
        axis = "Y";direction=false;
    }
    else if( key == "Right" ) {
        axis = "X";direction=true;
    }
    else if( key == "Left"  ) {
        axis = "X";direction=false;
    }
    else if (key == "+"){
        axis = "+";direction=true;
    }
    else if (key == "-") {
        axis = "-";direction=false;
    }
    else if (key == "X_ON"){
        sourceCommand = true;
        emit signalSourceByKeys(sourceCommand) ;
    }
    else if (key == "X_OFF"){
        sourceCommand = false;
        emit signalSourceByKeys(sourceCommand) ;
    }
    else if (key == "DETECTOR_ON"){
        detectorCommand = true;
        emit signalDetectorByKeys(detectorCommand) ;
    }
    else if (key == "DETECTOR_OFF"){
        detectorCommand = false;
        emit signalDetectorByKeys(detectorCommand) ;
    }
    else if (key == "IMAGE"){
        emit signalCaptureImageByKeys() ;
    }

    if(status == "pressed"){
        command = "start";
    }
    else if(status == "released"){
        command = "stop";
    }

    emit signalMoveByArrowKeys(axis ,  direction , command);
}

QVariantList DeviceHandler::getAllDevices (){
    QVariantList qvarList;
    for(auto d = allPartitions.begin(); d!=allPartitions.end(); d++){

        auto partitionBaseDevice = fmt::format(
                    "{{"
                    "            \"device_name\":\"{}\","
                    "            \"device_halname\":\"{}\","
                    "            \"device_vendor\":\"{}\","
                    "            \"device_model\":\"{}\","
                    "            \"device_serial\":\"{}\","
                    "            \"partition_name\":\"{}\","
                    "            \"path\":\"{}\","
                    "            \"free\":\"{}\","
                    "            \"used\":\"{}\","
                    "            \"label\":\"{}\","
                    "            \"fsmode\":\"{}\","
                    "            \"mount_point\":\"{}\","
                    "            \"has_update\":\"{}\","
                    "            \"update_path\":\"{}\""

                    "}}",
                    d->DeviceName.c_str(),
                    d->DeviceHalname.c_str(),
                    d->DeviceVendor.c_str(),
                    d->DeviceModel.c_str(),
                    d->DeviceSerial.c_str(),
                    d->Name.c_str(),
                    d->Path.c_str(),
                    d->Free+"GB" ,
                    d->Used +"GB",
                    d->Label.c_str() ,
                    d->Fsmode.c_str() ,
                    d->MountPoint.c_str() ,
                    d->HasUpdate ,
                    d->Updatepath.c_str());


        //fmt::print("\n\n\n {} \n\n\n", partitionBaseDevice.c_str());

        qvarList.append(QString::fromStdString(partitionBaseDevice.c_str()));
    }
    return qvarList;

}

QVariantList DeviceHandler::getUpdateDevices (){
    QVariantList qvarList;
    for(auto d = updatePartitions.begin(); d!=updatePartitions.end(); d++){

        Log("Get Update Function");


        if(d->HasUpdate){

            auto partitionBaseDevice = fmt::format(
                        "{{"
                        "            \"device_name\":\"{}\","
                        "            \"device_halname\":\"{}\","
                        "            \"device_vendor\":\"{}\","
                        "            \"device_model\":\"{}\","
                        "            \"device_serial\":\"{}\","
                        "            \"partition_name\":\"{}\","
                        "            \"path\":\"{}\","
                        "            \"free\":\"{}\","
                        "            \"used\":\"{}\","
                        "            \"label\":\"{}\","
                        "            \"fsmode\":\"{}\","
                        "            \"mount_point\":\"{}\","
                        "            \"has_update\":\"{}\","
                        "            \"update_path\":\"{}\""
                        "}}",
                        d->DeviceName.c_str(),
                        d->DeviceHalname.c_str(),
                        d->DeviceVendor.c_str(),
                        d->DeviceModel.c_str(),
                        d->DeviceSerial.c_str(),
                        d->Name.c_str(),
                        d->Path.c_str(),
                        d->Free+"GB" ,
                        d->Used +"GB",
                        d->Label.c_str() ,
                        d->Fsmode.c_str() ,
                        d->MountPoint.c_str() ,
                        d->HasUpdate ,
                        d->Updatepath.c_str());


            //fmt::print("---------\n\n\n {} \n\n\n", partitionBaseDevice.c_str());

            qvarList.append(QString::fromStdString(partitionBaseDevice.c_str()));

        }
    }
    return qvarList;
}

