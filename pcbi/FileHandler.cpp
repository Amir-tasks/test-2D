#include "FileHandler.h"

FileHandler::FileHandler(const std::string &rootProject, const std::string &originalExtension, const std::string &thumbnailExtension)
    : file(rootProject, originalExtension, thumbnailExtension)
{

}

void FileHandler::Log(std::string msg)
{
#if defined DEBUG_FILE || defined DEBUG
    std::cout << "file handler: " << msg << std::endl;
#endif
}

QString FileHandler::getRootProject()
{
    return QString(this->file.getRootProject().c_str());
}

QString FileHandler::getThumbnailFormat()
{
    return QString(this->file.getThumbnailFormat().c_str());
}

QString FileHandler::getOriginalFormat()
{
    return QString(this->file.getOriginalFormat().c_str());
}

bool FileHandler::isFileExist(QString path)
{
    return this->file.isFileExist(path.toStdString());
}

bool FileHandler::isOriginalImageExists(int projectId, QString filename)
{
    return this->file.isOriginalImageExists(projectId, filename.toStdString());
}

bool FileHandler::isThumbnailImageExists(int projectId, QString filename)
{
    return this->file.isThumbnailImageExists(projectId, filename.toStdString());
}

bool FileHandler::isGainExists(int projectId)
{
    return this->file.isGainExists(projectId);
}

bool FileHandler::isOffsetExists(int projectId)
{
    return this->file.isOffsetExists(projectId);
}

void FileHandler::removeGainOffset(int projectId)
{
    this->file.removeGainOffset(projectId);
}

void FileHandler::deleteProjectImage(int projectId, QString filename)
{
    this->file.deleteProjectImage(projectId, filename.toStdString());
}
