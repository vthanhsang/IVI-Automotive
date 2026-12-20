QT += quick
QT += location positioning
QT += multimedia network websockets

CONFIG += c++17
TRANSLATIONS += \
    translations/app_en.ts \
    translations/app_vi.ts

# The following define makes your compiler emit warnings if you use
# any Qt feature that has been marked deprecated (the exact warnings
# depend on your compiler). Refer to the documentation for the
# deprecated API to know how to port your code away from it.
DEFINES += QT_DEPRECATED_WARNINGS

# You can also make your code fail to compile if it uses deprecated APIs.
# In order to do so, uncomment the following line.
# You can also select to disable deprecated APIs only up to a certain version of Qt.
#DEFINES += QT_DISABLE_DEPRECATED_BEFORE=0x060000    # disables all the APIs deprecated before Qt 6.0.0

SOURCES += \
    main.cpp \
    languages/LanguageManager.cpp \
    theme/ThemeManager.cpp \
    # display/DisplayController.cpp \
    sysmonitor/SystemMonitor.cpp \
    controllers/MusicController.cpp \
    controllers/WeatherController.cpp \
    controllers/AIAssistantController.cpp \
    controllers/AIWebSocketClient.cpp \
    controllers/ServerConfig.cpp \
    controllers/PhotonGeocoder.cpp \
    controllers/NavigationState.cpp \
    controllers/CanManager.cpp \
    controllers/VehicleController.cpp \
    ota/OtaUpdater.cpp \
    controllers/OverspeedMonitor.cpp

HEADERS += \
    languages/LanguageManager.h \
    theme/ThemeManager.h \
    # display/DisplayController.h \
    sysmonitor/SystemMonitor.h \
    controllers/MusicController.h \
    controllers/WeatherController.h \
    controllers/AIAssistantController.h \
    controllers/AIWebSocketClient.h \
    controllers/ServerConfig.h \
    controllers/PhotonGeocoder.h \
    controllers/NavigationState.h \
    controllers/CanManager.h \
    controllers/VehicleController.h \
    ota/OtaUpdater.h \
    controllers/OverspeedMonitor.h

RESOURCES += qml.qrc

# Version được CI truyền vào qua biến môi trường APP_VERSION
APP_VERSION = $$(APP_VERSION)
isEmpty(APP_VERSION): APP_VERSION = 1.0.0
DEFINES += APP_VERSION=\\\"$$APP_VERSION\\\"
# Additional import path used to resolve QML modules in Qt Creator's code model
QML_IMPORT_PATH =

# Additional import path used to resolve QML modules just for Qt Quick Designer
QML_DESIGNER_IMPORT_PATH =

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target
