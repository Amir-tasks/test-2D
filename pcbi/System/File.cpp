#include "pcbi/System/File.h"

/*
 *
 *
 *
 *
 */


File::File(const std::string &rootProject, const std::string &originalExtension, const std::string &thumbnailExtension)
    : RootProject(rootProject), OriginalExtension(originalExtension), ThumbnailExtension(thumbnailExtension)
{

}


void File::Log(std::string msg)
{
#if defined DEBUG_FILE || defined DEBUG
    std::cout << "file: " << msg << std::endl;
#endif
}

std::string File::getRootProject()
{
    return this->RootProject;
}

std::string File::getThumbnailFormat()
{
    return ThumbnailExtension;
}

std::string File::getOriginalFormat()
{
    return OriginalExtension;
}


bool File::isFileExist(std::string path)
{
    //    std::ifstream f;
    //    f.open(path.toStdString().c_str());
    //    if(f)
    //    {
    //        return true;
    //    }
    //    else
    //    {
    //        return false;
    //    }

    // fastest way to check if a file exists
    //https://stackoverflow.com/a/12774387
    struct stat buffer;
    return (stat(path.c_str(), &buffer) == 0);
}

//bool FileHandler::isDirectoryExist(QString path)
//{
//    return false;
//}

bool File::isOriginalImageExists(int projectId, std::string filename)
{
    auto path = RootProject + std::to_string(projectId) + "/org/" + filename + OriginalExtension;
    std::cout<<"path--"<<path<<std::endl;
    return isFileExist(path);
}


bool File::isThumbnailImageExists(int projectId, std::string filename)
{
    auto path = RootProject + std::to_string(projectId) + "/thumb/" + filename + ThumbnailExtension;
    return isFileExist(path);
}


std::string File::getGainPath(int projectId)
{
    return RootProject + std::to_string(projectId) + "/gain" + OriginalExtension;
}

std::string File::getOffsetPath(int projectId)
{
    return RootProject + std::to_string(projectId) + "/offset" + OriginalExtension;
}

std::string File::getOrgProjectImagePath(int projectId, std::string filename)
{
    return RootProject + std::to_string(projectId) + "/org/" + filename + OriginalExtension;
}

std::string File::getThumbProjectImagePath(int projectId, std::string filename)
{
    return RootProject + std::to_string(projectId) + "/thumb/" + filename + ThumbnailExtension;
}

bool File::isGainExists(int projectId)
{
    auto path = getGainPath(projectId);
    return isFileExist(path.c_str());
}

bool File::isOffsetExists(int projectId)
{
    auto path = getOffsetPath(projectId);
    return isFileExist(path.c_str());
}

void File::removeGainOffset(int projectId)
{
    auto directoryOffset = RootProject + std::to_string(projectId) + "/offset" + OriginalExtension;
    auto directoryGain = RootProject + std::to_string(projectId) + "/gain" + OriginalExtension;
    system(fmt::format("rm -rf {}", directoryOffset).c_str());
    system(fmt::format("rm -rf {}", directoryGain).c_str());
}

void File::deleteProjectImage(int projectId, std::string filename)
{
    auto orgPath = getOrgProjectImagePath(projectId, filename);
    auto thumbPath = getThumbProjectImagePath(projectId, filename);

    Log("removing: " + orgPath);
    Log("removing:" + thumbPath);

    system(fmt::format("rm -rf {}", orgPath).c_str());
    system(fmt::format("rm -rf {}", thumbPath).c_str());

}
