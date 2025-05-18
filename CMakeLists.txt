cmake_minimum_required(VERSION 3.14)

project(p103 VERSION 2 LANGUAGES CXX)

set(CMAKE_INCLUDE_CURRENT_DIR ON)

set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)


set(CMAKE_PREFIX_PATH "/opt/pylon/lib")

find_package(fmt REQUIRED)
find_package(jsoncpp REQUIRED)
find_package(PostgreSQL REQUIRED)
find_package(CURL REQUIRED)
find_package(OpenCV REQUIRED)
find_package(Boost 1.40 COMPONENTS program_options REQUIRED )
find_package(QT NAMES Qt6 Qt5 COMPONENTS Core Quick REQUIRED)
find_package(Qt${QT_VERSION_MAJOR} COMPONENTS Core Quick QuickControls2 Widgets REQUIRED)

# try to find pylon libs
find_package(Pylon QUIET)


if (NOT ${Pylon_FOUND})
    message("pylon not found. so we use custom cmake file")
    include("${CMAKE_CURRENT_SOURCE_DIR}/cmake/FindPylon.cmake")
endif()

if (NOT ${Pylon_FOUND})
    message("also not found")
else()
    message("also found")
endif()



include_directories(/opt/pylon/include)
include_directories(${JsonCpp_INCLUDE_DIR})
include_directories(${Boost_INCLUDE_DIR})
include_directories(${PostgreSQL_INCLUDE_DIRS})




set(PROJECT_SOURCES
    pcbi/ImageProcessing.h
    pcbi/ImageProcessing.cpp

    pcbi/Core/QKeyValue.h
    pcbi/Core/QKeyValue.cpp

    pcbi/Core/MagnificationHandler.h
    pcbi/Core/MagnificationHandler.cpp
    pcbi/Core/MovementLimiter.h
    pcbi/Core/MovementLimiter.cpp


    pcbi/Threads/DetectorThread.h
    pcbi/Threads/DetectorThread.cpp

    pcbi/Threads/MessageRouter.h
    pcbi/Threads/MessageRouter.cpp

    pcbi/Threads/IPCameraThread.h
    pcbi/Threads/IPCameraThread.cpp

    pcbi/Request/GCURequestHandler.cpp
    Request/CCURequestHandler.cpp
    pcbi/Request/devcomrequesthandler.cpp
    pcbi/Request/RequestHandler.h
    pcbi/Request/GCURequestHandler.h
    Request/CCURequestHandler.h
    pcbi/Request/devcomrequesthandler.h
    Hardware/CCUHandler.h
    Hardware/CCUHandler.cpp
    pcbi/Hardware/GCUHandler.h
    pcbi/Hardware/GCUHandler.cpp
    pcbi/Hardware/DeviceHandler.h
    pcbi/Hardware/DeviceHandler.cpp

    pcbi/FileHandler.cpp
    pcbi/FileHandler.h

    pcbi/Database/DatabaseHandler.cpp
    pcbi/Database/DatabaseHandler.h
    pcbi/Database/Repositories/RoleRepository.cpp
    pcbi/Database/Repositories/RoleRepository.h
    pcbi/Database/Repositories/UserRepository.cpp
    pcbi/Database/Repositories/UserRepository.h
    pcbi/Database/Repositories/CustomerRepository.h
    pcbi/Database/Repositories/CustomerRepository.cpp
    pcbi/Database/Repositories/CategoryRepository.h
    pcbi/Database/Repositories/CategoryRepository.cpp
    pcbi/Database/Repositories/ProjectRepository.h
    pcbi/Database/Repositories/ProjectRepository.cpp
    pcbi/Database/Repositories/CalibrationRepository.h
    pcbi/Database/Repositories/CalibrationRepository.cpp
    
    pcbi/System/Monitor.cpp
    pcbi/System/Monitor.h
    pcbi/System/SystemStat.cpp
    pcbi/System/SystemStat.h
    pcbi/System/File.h
    pcbi/System/File.cpp

    pcbi/Provider/RealtimeImageProvider.h
    pcbi/Provider/RealtimeImageProvider.cpp
    pcbi/Provider/ImageProcessingProvider.h
    pcbi/Provider/ImageProcessingProvider.cpp
    pcbi/Provider/VisibleImageProvider.h
    pcbi/Provider/VisibleImageProvider.cpp

    pcbi/armanclass.cpp
    pcbi/armanclass.h

    pcbi/filemanager.cpp
    pcbi/filemanager.h
	
    config.h
    
    pcbi/main.cpp
    pcbi/qml.qrc
    )


add_executable(${PROJECT_NAME}
    ${PROJECT_SOURCES}
    )




target_compile_definitions(${PROJECT_NAME}
    PRIVATE $<$<OR:$<CONFIG:Debug>,$<CONFIG:RelWithDebInfo>>:QT_QML_DEBUG>)
target_link_libraries(${PROJECT_NAME}
    PRIVATE Qt${QT_VERSION_MAJOR}::Core
    Qt${QT_VERSION_MAJOR}::Quick
    Qt${QT_VERSION_MAJOR}::QuickControls2
    Qt${QT_VERSION_MAJOR}::Widgets

    ${OpenCV_LIBS}
    ${Pylon_LIBRARIES}
    ${Boost_LIBRARIES}
    fmt::fmt
    stdc++fs
    -lncurses

    -lcurl
    -ljsoncpp
    -lpqxx -lpq

    )

set_target_properties(${PROJECT_NAME} PROPERTIES
    MACOSX_BUNDLE_GUI_IDENTIFIER ArmanMojFanavar.com
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
    )

