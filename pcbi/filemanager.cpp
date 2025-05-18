#include "filemanager.h"
#include "QDir"
#include<math.h>
#include <QDebug>
#include<iostream>
#include "pcbi/Database/DatabaseHandler.h"
#include <jsoncpp/json/json.h>

void FileManager::copyN(const QString &sourceFolder, const QStringList &files, const QString &destFolder,const QString newname,const int serialfrom)
{
    mSourceFolder = sourceFolder;
    mDestFolder = destFolder;
    mFileList = files;
    mMinimum = 0;
    isimage=true;
    change_name_to=newname;
    serial_start_from=serialfrom;
    mStatus = 1;
    mMaximum = fileSize(sourceFolder, mFileList);
    emit minimumChanged(mMinimum);
    emit maximumChanged(mMaximum);
    if (!isRunning())
        start();
}

void FileManager::copy(const QString &sourceFolder, const QString &destFolder)
{
    mSourceFolder = sourceFolder;
    mDestFolder = destFolder;
    mFileList = getFolderContents(sourceFolder);
    mMinimum = 0;
    isimage=false;
    change_name_to="";
    mStatus = 1;
    mMaximum = fileSize(sourceFolder, mFileList);
    emit minimumChanged(mMinimum);
    emit maximumChanged(mMaximum);
    if (!isRunning())
        start();

}
void FileManager::logFilescopy(const QString &destFolder)
{
    mSourceFolder=LOGS_PATH;
    mDestFolder = destFolder+"/AMF_"+PNAME+"/logs";
    mFileList = getLogFilesList();
    mMinimum = 0;
    isimage=false;
    change_name_to="";
    //qDebug() << mFileList.at(0).toStdString().c_str();

    mStatus = 1;
    mMaximum = fileSize(mSourceFolder, mFileList);
    emit minimumChanged(mMinimum);
    emit maximumChanged(mMaximum);
    if (!isRunning())
        start();
    //        Qt::flush;
}

bool FileManager::amountValidation(QString needSpace , QString freeSpace){
    std::string freeStr = freeSpace.toStdString();
    std::string freeNumStr =  freeStr.substr(0, freeStr.size()-2);
    float freeFlt = std::stof(freeNumStr);
    int freeInt = (int)(freeFlt* 10);
    std::string needSpaceStr = needSpace.toStdString();
    std::string needSpaceNumStr = needSpaceStr.substr(0, needSpaceStr.size()-3);
    float devidedResult = std::stof(needSpaceNumStr)/100;
    int needInt = ceil(devidedResult);
    return (freeInt <needInt)?(false):(true);
}
double FileManager::minimum() const
{
    return mMinimum;
}

double FileManager::maximum() const
{
    return mMaximum;
}

double FileManager::progress() const
{
    return mProgress;
}

int FileManager::status() const
{
    return mStatus;
}

QStringList FileManager::getLogFilesList() const
{
    QStringList fileList;
    std::function<bool(const QString&, const QString&)> folderContents;
    folderContents = [&](const QString &sourceFolder, const QString &destFolder)->bool {
        QDir sourceDir(sourceFolder);

        if (!sourceDir.exists())
            return false;

        foreach (const QFileInfo &fileInfo, sourceDir.entryInfoList( QStringList() << "*.log.*", QDir::NoDotAndDotDot | QDir::NoSymLinks
                                                                     | QDir::Dirs | QDir::Files)) {
            QString srcFilePath = fileInfo.filePath();
            QString dstFilePath = destFolder.isEmpty() ? fileInfo.fileName() : destFolder + QDir::separator() + fileInfo.fileName();

            fileList.append(dstFilePath);
        }

        return true;
    };

    if (folderContents(LOGS_PATH, QString()))
        //        mFileList.operator+ fileList;
        return fileList;
    else
        return QStringList();
}

QStringList FileManager::getFolderContents(const QString &sourceFolder) const
{
    QStringList fileList;
    std::function<bool(const QString&, const QString&)> folderContents;
    folderContents = [&](const QString &sourceFolder, const QString &destFolder)->bool {
        QDir sourceDir(sourceFolder);

        if (!sourceDir.exists())
            return false;

        foreach (const QFileInfo &fileInfo, sourceDir.entryInfoList(QDir::NoDotAndDotDot | QDir::NoSymLinks
                                                                    | QDir::Dirs | QDir::Files)) {
            QString srcFilePath = fileInfo.filePath();
            QString dstFilePath = destFolder.isEmpty() ? fileInfo.fileName() : destFolder + QDir::separator() + fileInfo.fileName();
            if (fileInfo.isDir()) {
                if (!folderContents(srcFilePath, dstFilePath))
                    return false;
            } else {
                fileList.append(dstFilePath);
            }
        }

        return true;
    };

    if (folderContents(sourceFolder, QString()))
        return fileList;
    else
        return QStringList();
}

qint64 FileManager::fileSize(const QString &sourceFolder, const QStringList &fileList)
{
    qint64 total = 0;

    foreach (const QString &fileName, fileList)
        total += QFile(sourceFolder + QDir::separator() + fileName).size();

    return total;
}

void FileManager::copyFiles()
{
    qint64 bufferSize = 4194304222;
    QByteArray buffer;
    mProgress = 0;
    emit progressChanged(mProgress);
    int counter=serial_start_from;
    foreach (const QString &fileName, mFileList) {
        //        if()
        QString srcFilePath = mSourceFolder + QDir::separator() + fileName;
        QFile srcFile(srcFilePath);
        if(isimage){
            auto databaseHandler = std::make_unique<DatabaseHandler>() ;

            QString fileNameWithType = fileName ;
            QStringList pices = fileNameWithType.split(".") ;
            QString fileNameWithoutType = pices.value(0) ;
            QString fileType = pices.value(1) ;

            QVariant getData =  databaseHandler->getProjectImageByFilename(fileNameWithoutType) ;
            if(getData==-1){
                emit runtimeError("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۳۱)");
                return;
            }

            Json::Reader reader;
            Json::Value root;
            reader.parse((getData.toString()).toStdString(), root, true);

            auto imageid = root["id"].asInt();
            auto voltage = root["voltage"].asInt();
            auto current = root["current"].asInt() ;
            auto gain = root["gamma"].asInt();
            auto exposerTime = root["exposure"].asInt();
            auto label = root["label"].asString();
            auto project_id = root["project_id"].asInt();

            QVariantList serials =  databaseHandler->getLabelList(imageid) ;
            if(serials.length() && serials[0]==-1){
                emit runtimeError("Error", "خطای بانک اطلاعاتی(کد خطا: ۲۵۵)");
                return;
            }
//            QString project_name  =  databaseHandler->projectNameGetById(project_id).toString() ;
            QString newfileName = ((QString(label.c_str()) == QString("NaN"))) ? fileNameWithoutType  : fileNameWithoutType + "-" + QString(label.c_str())  ;
            if(change_name_to.length()) newfileName=change_name_to+"-"+QString::number(counter++);
            QString dstFilePath = mDestFolder + QDir::separator() + newfileName + "." + fileType ;
            QFile dstFile(dstFilePath);

            QFileInfo dst(dstFilePath);
            QDir dir = dst.dir();
            if (!dst.isDir() && !dir.exists())
                dir.mkpath(dir.path());
            emit progressChanged(mProgress);

            emit footerImageSignal(dstFilePath , srcFilePath , voltage , current , gain ,exposerTime  , label.c_str(),serials) ;
            //        std::cout<<dstFilePath.toStdString()<<std::endl;
        if (srcFile.open(QIODevice::ReadOnly) && dstFile.open(QIODevice::WriteOnly)) {
            qint64 internalBufferSize = srcFile.size() < bufferSize ? srcFile.size() : bufferSize;
            while (1) {
                buffer = srcFile.read(internalBufferSize);
                if (buffer.isEmpty())
                    break;

                dstFile.write(buffer);
                mProgress += internalBufferSize;
                emit progressChanged(mProgress);
            }
        }
        srcFile.close();
        dstFile.close();
        }
        else{
            QString dstFilePath = mDestFolder + QDir::separator() + fileName;
            QFile dstFile(dstFilePath);

            QFileInfo dst(dstFilePath);
            QDir dir = dst.dir();
            if (!dst.isDir() && !dir.exists())
                dir.mkpath(dir.path());
            emit progressChanged(mProgress);

        if (srcFile.open(QIODevice::ReadOnly) && dstFile.open(QIODevice::WriteOnly)) {
            qint64 internalBufferSize = srcFile.size() < bufferSize ? srcFile.size() : bufferSize;
            while (1) {
                buffer = srcFile.read(internalBufferSize);
                if (buffer.isEmpty())
                    break;

                dstFile.write(buffer);
                mProgress += internalBufferSize;
                emit progressChanged(mProgress);
            }
        }
        srcFile.close();
        dstFile.close();
        }
    }
    mStatus = 2;
    emit statusChanged(mStatus);
}

void FileManager::resetProgress(){
    mProgress = 0;
    emit progressChanged(mProgress);
    mStatus = 0;
    emit statusChanged(mStatus);
}

void FileManager::run()
{
    try{
        copyFiles();
    }
    catch(...){

    }
}
