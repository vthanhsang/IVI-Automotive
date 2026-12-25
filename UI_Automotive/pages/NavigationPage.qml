import QtQuick
import QtQuick.Controls
import QtLocation
import QtPositioning
import theme
import IVI.Services 1.0          // PhotonGeocoder (registered in main.cpp)
import "../components"

Item {
    id: navPage
    anchors.fill: parent

    // ── i18n reactivity ───────────────────────────────────
    property int languageRevision: 0

    Connections {
        target: typeof languageManager !== "undefined" ? languageManager : null

        function onLanguageChanged() {
            navPage.languageRevision++
            navPage.refreshLocalizedStrings()
        }
    }

    // ── Theme tokens (reactive theo Light/Dark) ───────────
    readonly property color surfaceSolid:  Theme.isDark ? "#0C101B" : "#FFFFFF"
    readonly property color surfaceGlass:  Theme.isDark ? "#D90C101B" : "#EBFFFFFF"
    readonly property color surfaceBanner: Theme.isDark ? "#CC0C101B" : "#F0FFFFFF"
    readonly property color surfaceSubtle: Theme.isDark ? "#1A2236" : "#EFF2F7"
    readonly property color surfaceHover:  Theme.isDark ? "#1F2940" : "#E5ECF6"
    readonly property color borderColor:   Theme.isDark ? "#232D42" : "#D1D5DB"
    readonly property color dividerColor:  Theme.isDark ? "#1C2436" : "#E5E7EB"
    readonly property color textPrimary:   Theme.isDark ? "#F3F4F6" : "#111827"
    readonly property color textSecondary: Theme.isDark ? "#9CA3AF" : "#4B5563"
    readonly property color textMuted:     "#6B7280"
    readonly property color accentColor:   Theme.mpAccent
    readonly property color iconBgColor:   Theme.isDark ? "#262F80ED" : "#1A2F80ED"

    // ── Voice navigation state ────────────────────────────
    property var  voiceQueries: []
    property int  voiceIdx: 0
    property bool voiceSearching: false
    property bool voiceNearest: false

    // ── Map & zoom state ──────────────────────────────────
    readonly property real minZoom: 3
    readonly property real maxZoom: 19
    property bool followVehicle: true
    property bool zoomAnimating: true
    property var  pendingTapCoord: QtPositioning.coordinate(0, 0)
    property real zoomRepeatDelta: 0
    property bool zoomHeld: false

    // ── Route & position state ────────────────────────────
    property var  currentPos: QtPositioning.coordinate(16.02792, 108.2382) // Đà Nẵng
    property var  destPos: QtPositioning.coordinate(0, 0)
    property bool hasRoute: false
    property bool hasDest: false        // đã chọn điểm đến → hiện marker (kể cả khi route chưa tính xong)
    property bool isNavigating: false
    property string distanceText: ""
    property string timeText: ""
    property string destName: ""

    // ── CAN / demo speed-driven navigation ────────────────
    property real traveledDist: 0
    property real lastDriveMs: 0
    readonly property bool canOnline: (typeof vehicleController !== "undefined") && vehicleController.online
    readonly property int  liveSpeedKmh: canOnline ? Math.max(0, vehicleController.speed) : 0
    readonly property real demoSpeedKmh: routeTotalDist > 0
                                         ? Math.max(40, Math.min(120, Math.round((routeTotalDist / 60.0) * 3.6)))
                                         : 50
    readonly property real activeSpeedKmh: canOnline ? liveSpeedKmh : demoSpeedKmh
    readonly property bool isBusy: photon.busy || routeModel.status === RouteModel.Loading

    // ── Maneuver / route progress data ────────────────────
    property var  routeLat: []          // lat của từng điểm trên path
    property var  routeLon: []          // lon của từng điểm trên path
    property var  routeCum: []          // khoảng cách tích lũy (m) theo path
    property var  maneuvers: []         // [{idx, dir, raw, arrive}]
    property real routeTotalDist: 0     // tổng độ dài path (m) – dùng để nội suy
    property real routeMeters: 0        // route.distance từ routing engine
    property real routeSeconds: 0       // route.travelTime từ routing engine
    property int  manPtr: 0             // maneuver tiếp theo đang trỏ tới
    property string maneuverDistText: ""
    property string maneuverLabel: ""
    property string maneuverIcon: ""

    // ── Đường xanh: chỉ vẽ phần CÒN LẠI phía trước xe ──────
    property var  routePathCoords: []   // toàn bộ coordinate của route (JS array)
    property var  drawPath: []          // phần đang vẽ (bind vào 2 MapPolyline)
    property real trimMs: 0             // throttle cập nhật đường xanh

    // ── Chọn điểm đến bằng cách chạm lên map ──────────────
    property bool hasPick: false
    property var  pickPos: QtPositioning.coordinate(0, 0)
    property bool autoStart: false      // "Go here" → route xong tự chạy luôn

    // ── OSM Plugin (disk cache + disable providers repo) ──
    Plugin {
        id: mapPlugin
        name: "osm"

        PluginParameter {
            name: "osm.useragent"
            value: "IVI-Automotive"
        }

        PluginParameter {
            name: "osm.mapping.custom.host"
            value: "https://tile.openstreetmap.org/"
        }

        PluginParameter {
            name: "osm.mapping.providersrepository.disabled"
            value: true
        }

        PluginParameter {
            name: "osm.mapping.cache.directory"
            value: typeof osmCacheDir !== "undefined" ? osmCacheDir : ""
        }

        PluginParameter {
            name: "osm.mapping.cache.disk.cost_strategy"
            value: "bytesize"
        }

        PluginParameter {
            name: "osm.mapping.cache.disk.size"
            value: 67108864
        }
    }

    // ── Custom Geocode ListModel ──────────────────────────
    ListModel {
        id: geocodeListModel
    }

    // ── Photon geocoder (C++ / auto-HTTPS theo SSL support) ─
    PhotonGeocoder {
        id: photon
        limit: 5

        onResultsReady: function(results) {
            if (navPage.voiceSearching) {
                navPage.voiceResults(results)
                return
            }

            geocodeListModel.clear()

            for (var i = 0; i < results.length; i++)
                geocodeListModel.append(results[i])

            if (results.length > 0) {
                searchList.visible = true
            } else {
                navPage.showStatus(qsTr("No results found"), true, true)
            }
        }

        onSearchFailed: function(message) {
            if (navPage.voiceSearching) {
                navPage.voiceSearching = false
                photon.limit = 5
                navPage.reportVoice({ found: false })
            }
            navPage.showStatus(message, true, false)
        }
    }

    // ── RouteModel ────────────────────────────────────────
    RouteModel {
        id: routeModel
        plugin: mapPlugin
        autoUpdate: false

        query: RouteQuery {
            id: routeQuery
            travelModes: RouteQuery.CarTravel
            routeOptimizations: RouteQuery.FastestRoute
        }

        onStatusChanged: {
            if (status === RouteModel.Loading) {
                // Ẩn route cũ ngay khi đang tính route mới
                navPage.hasRoute = false
                navPage.clearRouteData()
                statusText.visible = false
            } else if (status === RouteModel.Ready && count > 0) {
                var route = get(0)
                navPage.hasRoute = true
                navPage.buildRouteData(route)
                navPage.updateEtaAndGuidance()

                Qt.callLater(function() {
                    if (navPage.hasRoute && !navPage.isNavigating)
                        map.fitViewportToVisibleMapItems()
                })

                // "Go here" từ map → route tính xong là chạy luôn
                if (navPage.autoStart) {
                    navPage.autoStart = false
                    navPage.startNavigation()
                }
            } else if (status === RouteModel.Error) {
                navPage.autoStart = false
                navPage.showStatus(qsTr("Route error: %1").arg(errorString), true, false)
            }
        }
    }

    // ── MAP ───────────────────────────────────────────────
    Map {
        id: map
        anchors.fill: parent
        plugin: mapPlugin
        center: navPage.currentPos
        zoomLevel: 14
        minimumZoomLevel: navPage.minZoom
        maximumZoomLevel: navPage.maxZoom
        copyrightsVisible: false

        Behavior on zoomLevel {
            enabled: navPage.zoomAnimating
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        onSupportedMapTypesChanged: navPage.selectCustomMapType()
        Component.onCompleted: navPage.selectCustomMapType()

        // ── 2-finger pinch zoom around centroid (touchscreen)
        PinchHandler {
            id: mapPinchHandler
            target: null
            minimumPointCount: 2
            maximumPointCount: 2
            grabPermissions: PointerHandler.TakeOverForbidden

            property var startCentroid: QtPositioning.coordinate(0, 0)

            onActiveChanged: {
                if (active) {
                    pickDelayTimer.stop()
                    searchInput.focus = false
                    navPage.zoomAnimating = false
                    if (navPage.isNavigating)
                        navPage.followVehicle = false
                    startCentroid = map.toCoordinate(centroid.position, false)
                } else {
                    navPage.zoomAnimating = true
                }
            }

            onScaleChanged: function(delta) {
                if (delta <= 0)
                    return
                var nextZoom = map.zoomLevel + Math.log2(delta)
                map.zoomLevel = Math.max(navPage.minZoom, Math.min(navPage.maxZoom, nextZoom))
                map.alignCoordinateToPoint(startCentroid, centroid.position)
            }
        }

        // ── Mouse wheel zoom around pointer
        WheelHandler {
            id: mapWheelHandler
            onWheel: function(event) {
                var loc = map.toCoordinate(event.point.position, false)
                navPage.zoomAnimating = false
                var nextZoom = map.zoomLevel + (event.angleDelta.y / 120) * 0.6
                map.zoomLevel = Math.max(navPage.minZoom, Math.min(navPage.maxZoom, nextZoom))
                map.alignCoordinateToPoint(loc, event.point.position)
                navPage.zoomAnimating = true
                event.accepted = true
            }
        }

        // ── Single-finger pan / drag
        DragHandler {
            id: mapDragHandler
            target: null
            acceptedButtons: Qt.LeftButton
            maximumPointCount: 1
            enabled: !mapPinchHandler.active

            property real lastX: 0
            property real lastY: 0

            onActiveChanged: {
                if (active) {
                    pickDelayTimer.stop()
                    searchInput.focus = false
                    if (navPage.isNavigating)
                        navPage.followVehicle = false
                    lastX = 0
                    lastY = 0
                }
            }

            onTranslationChanged: {
                var dx = translation.x - lastX
                var dy = translation.y - lastY
                map.pan(-dx, -dy)
                lastX = translation.x
                lastY = translation.y
            }
        }

        // ── Single-tap pick / double-tap zoom
        TapHandler {
            id: mapTapHandler
            acceptedButtons: Qt.LeftButton

            onTapped: function(eventPoint, button) {
                searchInput.focus = false

                if (tapCount >= 2) {
                    pickDelayTimer.stop()
                    var loc = map.toCoordinate(eventPoint.position, false)
                    navPage.zoomAnimating = false
                    map.zoomLevel = Math.min(navPage.maxZoom, map.zoomLevel + 1)
                    map.alignCoordinateToPoint(loc, eventPoint.position)
                    navPage.zoomAnimating = true
                    if (navPage.isNavigating)
                        navPage.followVehicle = false
                } else if (!navPage.isNavigating) {
                    navPage.pendingTapCoord = map.toCoordinate(eventPoint.position, false)
                    pickDelayTimer.restart()
                }
            }
        }

        // ── Route polyline
        MapPolyline {
            id: routeLine
            visible: navPage.hasRoute
            line.color: navPage.accentColor
            line.width: 6
            path: navPage.drawPath
        }

        // ── Route outline (shadow)
        MapPolyline {
            id: routeLineShadow
            visible: navPage.hasRoute
            line.color: "#1a4a8a"
            line.width: 10
            path: navPage.drawPath
            z: routeLine.z - 1
        }

        // ── Current position marker
        MapQuickItem {
            id: currentMarker
            coordinate: navPage.currentPos

            anchorPoint.x: sourceItem.width / 2
            anchorPoint.y: sourceItem.height / 2

            zoomLevel: 0
            z: 10

            sourceItem: Item {
                width: 28
                height: 28

                // Pulse ring (chỉ chạy khi page đang hiển thị để tiết kiệm GPU Pi)
                Rectangle {
                    id: pulseRing

                    width: 28
                    height: 28
                    radius: 14

                    color: "transparent"
                    border.color: navPage.accentColor
                    border.width: 2

                    anchors.centerIn: parent
                    opacity: 0

                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        running: navPage.visible

                        NumberAnimation {
                            to: 0.6
                            duration: 900
                            easing.type: Easing.OutQuad
                        }

                        NumberAnimation {
                            to: 0.0
                            duration: 900
                            easing.type: Easing.InQuad
                        }
                    }

                    SequentialAnimation on scale {
                        loops: Animation.Infinite
                        running: navPage.visible

                        NumberAnimation {
                            to: 1.8
                            duration: 1800
                            easing.type: Easing.OutQuad
                        }

                        NumberAnimation {
                            to: 1.0
                            duration: 0
                        }
                    }
                }

                // Dot
                Rectangle {
                    width: 16
                    height: 16
                    radius: 8

                    color: navPage.accentColor
                    border.color: "#ffffff"
                    border.width: 2

                    anchors.centerIn: parent
                }
            }
        }

        // ── Pick marker (điểm vừa chạm trên map, chưa xác nhận đi)
        MapQuickItem {
            id: pickMarker

            coordinate: navPage.pickPos
            visible: navPage.hasPick

            anchorPoint.x: 14
            anchorPoint.y: 36

            z: 10

            sourceItem: Item {
                width: 28
                height: 36

                Rectangle {
                    width: 28
                    height: 28
                    radius: 14

                    color: "#f59e0b"
                    border.color: "#ffffff"
                    border.width: 2

                    anchors.top: parent.top

                    Text {
                        text: "●"
                        color: "#ffffff"
                        font.pixelSize: 12
                        anchors.centerIn: parent
                    }
                }

                Rectangle {
                    width: 4
                    height: 10

                    color: "#f59e0b"
                    radius: 2

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                }
            }
        }

        // ── Destination marker (hiện ngay khi chọn kết quả tìm kiếm)
        MapQuickItem {
            id: destMarker

            coordinate: navPage.destPos
            visible: navPage.hasDest

            anchorPoint.x: 14
            anchorPoint.y: 36

            z: 10

            sourceItem: Item {
                width: 28
                height: 36

                Rectangle {
                    width: 28
                    height: 28
                    radius: 14

                    color: "#ef4444"
                    border.color: "#ffffff"
                    border.width: 2

                    anchors.top: parent.top

                    Text {
                        text: "★"
                        color: "#ffffff"
                        font.pixelSize: 12
                        anchors.centerIn: parent
                    }
                }

                Rectangle {
                    width: 4
                    height: 10

                    color: "#ef4444"
                    radius: 2

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                }
            }
        }
    }

    // ── Timers for tap/double-tap & zoom hold-repeat ──────
    Timer {
        id: pickDelayTimer
        interval: 220
        repeat: false
        onTriggered: {
            if (!navPage.isNavigating)
                navPage.pickOnMap(navPage.pendingTapCoord)
        }
    }

    Timer {
        id: zoomHoldDelayTimer
        interval: 350
        repeat: false
        onTriggered: {
            navPage.zoomHeld = true
            navPage.applyZoomStep(navPage.zoomRepeatDelta)
            zoomRepeatTimer.start()
        }
    }

    Timer {
        id: zoomRepeatTimer
        interval: 180
        repeat: true
        onTriggered: navPage.applyZoomStep(navPage.zoomRepeatDelta)
    }

    // ── SEARCH BAR ────────────────────────────────────────
    Item {
        id: searchBar

        width: 400
        height: 44

        anchors.top: parent.top
        anchors.topMargin: 12
        anchors.horizontalCenter: parent.horizontalCenter

        z: 100

        Rectangle {
            anchors.fill: parent

            radius: 12
            color: navPage.surfaceSolid

            border.color: searchInput.activeFocus
                          ? navPage.accentColor
                          : navPage.borderColor

            border.width: 1

            Behavior on border.color {
                ColorAnimation {
                    duration: 150
                }
            }
        }

        // Search icon
        Text {
            text: "⌕"
            color: navPage.textSecondary
            font.pixelSize: 18

            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
        }

        TextInput {
            id: searchInput

            width: parent.width - 110
            height: parent.height

            anchors.left: parent.left
            anchors.leftMargin: 36

            verticalAlignment: TextInput.AlignVCenter

            color: navPage.textPrimary
            font.pixelSize: 13

            clip: true
            selectByMouse: true

            Text {
                text: { navPage.languageRevision; return qsTr("Search destination...") }
                color: navPage.textSecondary
                font: parent.font

                visible: parent.text.length === 0

                anchors.verticalCenter: parent.verticalCenter
            }

            onAccepted: doSearch()

            onTextChanged: {
                if (text.length === 0) {
                    searchList.visible = false
                    statusText.visible = false
                }
            }
        }

        // Clear button
        Text {
            text: "✕"
            color: navPage.textSecondary
            font.pixelSize: 18

            visible: searchInput.text.length > 0

            anchors.right: goBtn.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter

            MouseArea {
                anchors.fill: parent
                anchors.margins: -4

                onClicked: {
                    searchInput.text = ""
                    searchList.visible = false
                    statusText.visible = false
                }
            }
        }

        // Go button
        Rectangle {
            id: goBtn

            width: 60
            height: 32
            radius: 8

            color: navPage.accentColor

            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter

            Text {
                text: { navPage.languageRevision; return qsTr("Search") }
                color: "#ffffff"

                font.pixelSize: 10
                font.bold: true

                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent
                onClicked: doSearch()
            }
        }
    }

    // ── SEARCH RESULTS DROPDOWN ───────────────────────────
    Rectangle {
        id: searchList

        width: 400

        visible: false

        color: navPage.surfaceSolid

        border.color: navPage.borderColor
        border.width: 1

        radius: 10

        anchors.top: searchBar.bottom
        anchors.topMargin: 4
        anchors.horizontalCenter: parent.horizontalCenter

        z: 99

        height: Math.min(geocodeListModel.count, 5) * 44

        clip: true

        ListView {
            anchors.fill: parent

            model: geocodeListModel
            clip: true

            delegate: Item {
                width: parent.width
                height: 44

                Rectangle {
                    anchors.fill: parent
                    color: hoverArea.containsMouse
                           ? navPage.surfaceHover
                           : "transparent"
                }

                Rectangle {
                    width: parent.width - 20
                    height: 1

                    color: navPage.dividerColor

                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter

                    visible: index < geocodeListModel.count - 1
                }

                Text {
                    text: "📍"
                    font.pixelSize: 14

                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                }

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 36

                    anchors.right: parent.right
                    anchors.rightMargin: 12

                    anchors.verticalCenter: parent.verticalCenter

                    spacing: 2

                    Text {
                        width: parent.width
                        text: model.mainText
                        color: navPage.textPrimary
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: model.subText
                        color: navPage.textSecondary
                        font.pixelSize: 9
                        elide: Text.ElideRight
                        visible: text.length > 0
                    }
                }

                MouseArea {
                    id: hoverArea

                    anchors.fill: parent
                    hoverEnabled: true

                    onClicked: {
                        var loc = geocodeListModel.get(index)

                        selectDestination(
                            QtPositioning.coordinate(loc.lat, loc.lon),
                            loc.mainText
                        )

                        searchList.visible = false
                    }
                }
            }
        }
    }

    // ── LOADING INDICATOR ─────────────────────────────────
    Rectangle {
        id: loadingCard

        visible: navPage.isBusy

        height: 36
        width: loadingRow.implicitWidth + 28
        radius: 18

        color: navPage.surfaceGlass
        border.color: navPage.borderColor
        border.width: 1

        anchors.top: maneuverCard.visible ? maneuverCard.bottom : searchBar.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter

        z: 98

        Row {
            id: loadingRow
            anchors.centerIn: parent
            spacing: 8

            BusyIndicator {
                width: 20
                height: 20
                running: loadingCard.visible
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: {
                    navPage.languageRevision
                    return photon.busy
                           ? qsTr("Searching...")
                           : qsTr("Calculating route...")
                }
                color: navPage.textPrimary
                font.pixelSize: 11
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    // ── STATUS TEXT ───────────────────────────────────────
    Rectangle {
        id: statusText

        property string text: ""
        property bool isError: true

        visible: false

        width: Math.min(420, Math.max(220, statusLabel.implicitWidth + 32))
        height: 36

        radius: 10

        color: navPage.surfaceGlass

        border.color: isError ? "#ef4444" : "#10b981"
        border.width: 1

        anchors.top: maneuverCard.visible ? maneuverCard.bottom : searchBar.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter

        z: 98

        Text {
            id: statusLabel
            text: parent.text
            color: parent.isError ? "#ef4444" : "#10b981"
            font.pixelSize: 11
            font.bold: true
            elide: Text.ElideRight
            maximumLineCount: 1
            width: Math.min(implicitWidth, 388)
            anchors.centerIn: parent
        }
    }

    // Tự ẩn thông báo tạm
    Timer {
        id: statusHideTimer
        interval: 4000
        onTriggered: statusText.visible = false
    }

    // ── NEXT MANEUVER BANNER ──────────────────────────────
    Rectangle {
        id: maneuverCard

        width: 400
        height: 76
        radius: 14

        visible: navPage.hasRoute && navPage.maneuverLabel.length > 0

        color: navPage.surfaceBanner

        border.color: navPage.borderColor
        border.width: 1

        anchors.top: searchBar.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter

        z: 60

        Rectangle {
            id: maneuverIconBg

            width: 48
            height: 48
            radius: 24

            color: navPage.iconBgColor

            border.color: "#2F80ED66"
            border.width: 1

            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter

            Text {
                text: navPage.maneuverIcon
                color: navPage.accentColor
                font.pixelSize: 28
                font.bold: true
                anchors.centerIn: parent
            }
        }

        Column {
            anchors.left: maneuverIconBg.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter

            spacing: 2

            Text {
                width: parent.width
                text: navPage.maneuverDistText + "  " + navPage.maneuverLabel
                color: navPage.textPrimary
                font.pixelSize: 20
                font.bold: true
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: navPage.distanceText + "  ·  " + navPage.timeText
                color: navPage.textSecondary
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }
    }

    // ── PICK CONFIRM CARD ─────────────────────────────────
    Rectangle {
        id: pickCard

        width: 340
        height: 76
        radius: 14

        visible: navPage.hasPick && !navPage.isNavigating

        color: navPage.surfaceGlass

        border.color: navPage.borderColor
        border.width: 1

        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter

        z: 55

        // Chặn tap xuyên xuống map
        MouseArea {
            anchors.fill: parent
        }

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter

            spacing: 3

            Text {
                text: { navPage.languageRevision; return qsTr("Selected location") }
                color: navPage.textSecondary
                font.pixelSize: 10
            }

            Text {
                text: navPage.pickPos.latitude.toFixed(5) + ", " +
                      navPage.pickPos.longitude.toFixed(5)
                color: navPage.textPrimary
                font.pixelSize: 13
                font.bold: true
            }
        }

        Rectangle {
            id: pickCancel

            width: 40
            height: 40
            radius: 10

            color: navPage.surfaceSubtle
            border.color: navPage.borderColor
            border.width: 1

            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter

            Text {
                text: "✕"
                color: navPage.textPrimary
                font.pixelSize: 18
                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent
                onClicked: navPage.hasPick = false
            }
        }

        Rectangle {
            id: pickGo

            width: 104
            height: 40
            radius: 10

            color: navPage.accentColor

            anchors.right: pickCancel.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter

            Text {
                text: { navPage.languageRevision; return "▶ " + qsTr("Go here") }
                color: "#ffffff"
                font.pixelSize: 12
                font.bold: true
                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent
                onClicked: navPage.goToPick()
            }
        }
    }

    // ── ROUTE INFO CARD ───────────────────────────────────
    Rectangle {
        id: routeInfoCard

        width: 248
        height: infoColumn.implicitHeight + 28

        visible: navPage.hasRoute

        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20

        anchors.left: parent.left
        anchors.leftMargin: 16

        radius: 14

        color: navPage.surfaceSolid

        border.color: navPage.borderColor
        border.width: 1

        z: 50

        Behavior on height {
            NumberAnimation {
                duration: 200
            }
        }

        Column {
            id: infoColumn

            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 14

            spacing: 8

            // Destination name
            Text {
                width: parent.width
                text: navPage.destName
                color: navPage.textSecondary
                font.pixelSize: 10
                elide: Text.ElideRight
            }

            // Distance + Time row
            Row {
                spacing: 12

                Column {
                    spacing: 2

                    Text {
                        text: navPage.distanceText
                        color: navPage.textPrimary
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Text {
                        text: {
                            navPage.languageRevision
                            return navPage.isNavigating ? qsTr("remaining") : qsTr("distance")
                        }
                        color: navPage.textSecondary
                        font.pixelSize: 9
                    }
                }

                Rectangle {
                    width: 1
                    height: 36
                    color: navPage.dividerColor
                }

                Column {
                    spacing: 2

                    Text {
                        text: navPage.timeText
                        color: navPage.textPrimary
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Text {
                        text: {
                            navPage.languageRevision
                            return navPage.isNavigating ? qsTr("to arrive") : qsTr("est. time")
                        }
                        color: navPage.textSecondary
                        font.pixelSize: 9
                    }
                }
            }

            // CAN / Demo speed badge when navigating
            Rectangle {
                width: parent.width
                height: 24
                radius: 6
                visible: navPage.isNavigating
                color: navPage.surfaceSubtle
                border.color: navPage.dividerColor
                border.width: 1

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    spacing: 6

                    Rectangle {
                        width: 7
                        height: 7
                        radius: 3.5
                        anchors.verticalCenter: parent.verticalCenter
                        color: navPage.canOnline
                               ? (navPage.liveSpeedKmh === 0 ? "#f59e0b" : "#10b981")
                               : navPage.accentColor
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        color: navPage.textSecondary
                        font.pixelSize: 10
                        font.bold: true
                        text: {
                            navPage.languageRevision
                            if (navPage.canOnline) {
                                var label = qsTr("CAN · %1 km/h").arg(navPage.liveSpeedKmh)
                                return navPage.liveSpeedKmh === 0
                                       ? label + " · " + qsTr("Stopped")
                                       : label
                            }
                            return qsTr("%1 km/h").arg(Math.round(navPage.demoSpeedKmh))
                        }
                    }
                }
            }

            // Navigate / Stop button
            Rectangle {
                width: parent.width
                height: 30

                radius: 7

                color: navPage.isNavigating
                       ? (Theme.isDark ? "#2a1010" : "#FEE2E2")
                       : navPage.iconBgColor

                border.color: navPage.isNavigating
                              ? "#ef444466"
                              : "#2F80ED66"

                border.width: 1

                visible: navPage.hasRoute

                Text {
                    text: {
                        navPage.languageRevision
                        return navPage.isNavigating
                               ? "■ " + qsTr("Stop navigation")
                               : "▶ " + qsTr("Start navigation")
                    }

                    color: navPage.isNavigating
                           ? "#ef4444"
                           : navPage.accentColor

                    font.pixelSize: 11
                    font.bold: true

                    anchors.centerIn: parent
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        navPage.isNavigating
                        ? stopNavigation()
                        : startNavigation()
                    }
                }
            }
        }
    }

    // ── CAN / DEMO SPEED-DRIVEN NAVIGATION TIMER ──────────
    Timer {
        id: driveTimer
        interval: 50
        repeat: true
        running: navPage.isNavigating && navPage.hasRoute && navPage.routeTotalDist > 0

        onTriggered: {
            var now = Date.now()
            var dt = navPage.lastDriveMs > 0
                     ? Math.min(0.25, (now - navPage.lastDriveMs) / 1000.0)
                     : 0.05
            navPage.lastDriveMs = now

            var kmh = navPage.activeSpeedKmh
            if (kmh <= 0)
                return

            var scale = navPage.routeMeters > 0
                        ? (navPage.routeTotalDist / navPage.routeMeters)
                        : 1.0
            navPage.traveledDist += (kmh / 3.6) * dt * scale

            if (navPage.traveledDist >= navPage.routeTotalDist) {
                navPage.traveledDist = navPage.routeTotalDist
                navPage.updateProgress(navPage.routeTotalDist)
                navPage.arriveAtDestination()
            } else {
                navPage.updateProgress(navPage.traveledDist)
            }
        }
    }

    Connections {
        target: typeof vehicleController !== "undefined" ? vehicleController : null

        function onChanged() {
            if (navPage.isNavigating && navPage.hasRoute)
                navPage.updateEtaAndGuidance()
        }

        function onOnlineChanged() {
            if (navPage.isNavigating && navPage.hasRoute)
                navPage.updateEtaAndGuidance()
        }
    }

    // Page bị hủy → không để Home hiển thị chỉ đường "ma"
    Component.onDestruction: {
        if (typeof navigationState !== "undefined")
            navigationState.reset()
    }

    Connections {
        target: typeof navigationState !== "undefined" ? navigationState : null

        function onDestinationRequested() { navPage.consumeVoiceRequest() }

        function onVoiceConfirmed() {
            if (navPage.isNavigating)
                return

            if (navPage.hasRoute) {                 // đã chọn + route xong → chạy
                navPage.startNavigation()
                navPage.reportVoice({ started: true })
            } else if (navPage.hasDest) {           // đã chọn, route đang tính → xong là tự chạy
                navPage.autoStart = true
                navPage.reportVoice({ started: true })
            } else {                                // chưa chọn gì
                navPage.reportVoice({ needpick: true })
            }
        }

        function onVoiceCancelled() {
            if (navPage.isNavigating || navPage.hasRoute || navPage.hasDest)
                navPage.stopNavigation()
            else
                searchList.visible = false
        }
    }

    // Page vừa được tạo SAU khi lệnh giọng nói đã tới (main.qml vừa chuyển trang)
    Component.onCompleted: {
        if (typeof navigationState !== "undefined")
            consumeVoiceRequest()
    }

    // ── ZOOM CONTROLS ─────────────────────────────────────
    Column {
        spacing: 8

        anchors.right: parent.right
        anchors.rightMargin: 20

        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20

        z: 50

        // Zoom in
        Rectangle {
            width: 52
            height: 52
            radius: 10

            color: navPage.surfaceSolid
            border.color: navPage.borderColor
            border.width: 1
            opacity: map.zoomLevel >= navPage.maxZoom ? 0.45 : 1.0

            Text {
                text: "+"
                color: navPage.textPrimary
                font.pixelSize: 28
                font.bold: true
                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent
                onPressed: {
                    navPage.zoomHeld = false
                    navPage.zoomRepeatDelta = 0.5
                    zoomHoldDelayTimer.restart()
                }
                onReleased: {
                    zoomHoldDelayTimer.stop()
                    zoomRepeatTimer.stop()
                }
                onCanceled: {
                    zoomHoldDelayTimer.stop()
                    zoomRepeatTimer.stop()
                }
                onClicked: {
                    if (!navPage.zoomHeld)
                        navPage.applyZoomStep(1.0)
                    navPage.zoomHeld = false
                }
            }
        }

        // Zoom level readout
        Rectangle {
            width: 52
            height: 24
            radius: 6

            color: navPage.surfaceGlass
            border.color: navPage.borderColor
            border.width: 1

            Text {
                text: map.zoomLevel.toFixed(1)
                color: navPage.textSecondary
                font.pixelSize: 10
                font.bold: true
                anchors.centerIn: parent
            }
        }

        // Zoom out
        Rectangle {
            width: 52
            height: 52
            radius: 10

            color: navPage.surfaceSolid
            border.color: navPage.borderColor
            border.width: 1
            opacity: map.zoomLevel <= navPage.minZoom ? 0.45 : 1.0

            Text {
                text: "−"
                color: navPage.textPrimary
                font.pixelSize: 28
                font.bold: true
                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent
                onPressed: {
                    navPage.zoomHeld = false
                    navPage.zoomRepeatDelta = -0.5
                    zoomHoldDelayTimer.restart()
                }
                onReleased: {
                    zoomHoldDelayTimer.stop()
                    zoomRepeatTimer.stop()
                }
                onCanceled: {
                    zoomHoldDelayTimer.stop()
                    zoomRepeatTimer.stop()
                }
                onClicked: {
                    if (!navPage.zoomHeld)
                        navPage.applyZoomStep(-1.0)
                    navPage.zoomHeld = false
                }
            }
        }

        // Route overview
        Rectangle {
            width: 52
            height: 52
            radius: 10
            visible: navPage.hasRoute

            color: navPage.surfaceSolid
            border.color: navPage.borderColor
            border.width: 1

            Text {
                text: "⤢"
                color: navPage.textPrimary
                font.pixelSize: 22
                font.bold: true
                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    navPage.followVehicle = false
                    navPage.zoomAnimating = true
                    map.fitViewportToVisibleMapItems()
                }
            }
        }

        // Recenter on current position
        Rectangle {
            width: 52
            height: 52
            radius: 10

            color: (navPage.isNavigating && !navPage.followVehicle)
                   ? navPage.accentColor
                   : navPage.surfaceSolid
            border.color: (navPage.isNavigating && !navPage.followVehicle)
                          ? navPage.accentColor
                          : navPage.borderColor
            border.width: 1

            Text {
                text: "◎"
                color: (navPage.isNavigating && !navPage.followVehicle)
                       ? "#ffffff"
                       : navPage.accentColor
                font.pixelSize: 24
                font.bold: true
                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    navPage.followVehicle = true
                    navPage.zoomAnimating = true
                    map.center = navPage.currentPos
                    if (!navPage.isNavigating)
                        map.zoomLevel = 14
                }
            }
        }
    }

    // ── ON-SCREEN KEYBOARD ────────────────────────────────
    Keyboard {
        id: onScreenKeyboard
        targetInput: searchInput
    }

    // ── FUNCTIONS ─────────────────────────────────────────

    function selectCustomMapType() {
        var types = map.supportedMapTypes
        if (!types || types.length === 0)
            return

        for (var i = 0; i < types.length; i++) {
            if (types[i].style === MapType.CustomMap) {
                map.activeMapType = types[i]
                return
            }
        }
        map.activeMapType = types[types.length - 1]
    }

    function applyZoomStep(delta) {
        navPage.zoomAnimating = true
        map.zoomLevel = Math.max(navPage.minZoom, Math.min(navPage.maxZoom, map.zoomLevel + delta))
    }

    function showStatus(message, isError, autoHide) {
        statusText.text = message
        statusText.isError = isError
        statusText.visible = true
        if (autoHide)
            statusHideTimer.restart()
        else
            statusHideTimer.stop()
    }

    function refreshLocalizedStrings() {
        if (navPage.hasRoute) {
            navPage.updateEtaAndGuidance()
            navPage.updateManeuver(navPage.traveledDist)
        } else {
            publishGuidance()
        }
    }

    // Tìm kiếm qua Photon (C++). Kết quả quay về photon.onResultsReady / onSearchFailed
    function doSearch() {
        var q = searchInput.text.trim()

        if (q.length === 0)
            return
        voiceSearching = false
        photon.limit = 5

        statusText.visible = false
        searchList.visible = false

        geocodeListModel.clear()

        // Truyền vị trí hiện tại để Photon ưu tiên kết quả gần xe
        photon.search(q, navPage.currentPos.latitude, navPage.currentPos.longitude)
    }

    function selectDestination(coord, name) {
        // Hủy search đang chạy (nếu có)
        photon.cancel()

        // Đang dẫn đường mà chọn đích mới → hủy chuyến đi cũ
        if (navPage.isNavigating)
            stopNavigation()

        navPage.hasPick = false

        navPage.destPos  = coord
        navPage.destName = name
        searchInput.text = name

        // Hiện marker + dời map tới điểm được chọn
        navPage.hasDest = true
        navPage.zoomAnimating = true
        map.center = coord
        map.zoomLevel = 16

        // 1. Ẩn route cũ ngay lập tức
        navPage.hasRoute = false
        clearRouteData()

        // 2. Reset RouteModel — quan trọng
        routeModel.reset()

        // 3. Clear và set waypoints mới
        routeQuery.clearWaypoints()
        routeQuery.addWaypoint(navPage.currentPos)
        routeQuery.addWaypoint(coord)

        // 4. Update
        routeModel.update()
    }

    function startNavigation() {
        navPage.isNavigating = true
        navPage.followVehicle = true
        navPage.manPtr = 0
        navPage.trimMs = 0
        navPage.traveledDist = 0
        navPage.lastDriveMs = Date.now()

        navPage.zoomAnimating = true
        map.center = navPage.currentPos
        if (map.zoomLevel < 15.5)
            map.zoomLevel = 16

        navPage.updateProgress(0)
    }

    // Xóa toàn bộ chuyến đi: route, đường xanh, marker đích/chọn, maneuver, text tìm kiếm.
    // Xe giữ nguyên vị trí hiện tại (currentPos).
    function resetTrip() {
        navPage.isNavigating = false
        navPage.autoStart = false
        navPage.followVehicle = true
        navPage.traveledDist = 0
        navPage.lastDriveMs = 0

        navPage.hasRoute = false
        navPage.hasDest = false
        navPage.hasPick = false
        routeModel.reset()
        clearRouteData()

        navPage.destName = ""
        navPage.distanceText = ""
        navPage.timeText = ""

        searchInput.text = ""
        searchList.visible = false

        publishGuidance()   // isNavigating = false → Home ẩn thẻ chỉ đường
    }

    // Stop = HỦY hẳn chuyến đi tới điểm đã chọn
    function stopNavigation() {
        resetTrip()

        navPage.zoomAnimating = true
        map.center = navPage.currentPos
        map.zoomLevel = 14
    }

    // Chạm map → đặt điểm chọn (chưa đi, chờ bấm "Go here")
    function pickOnMap(coord) {
        searchList.visible = false
        statusText.visible = false

        navPage.pickPos = coord
        navPage.hasPick = true
    }

    // "Go here": đặt làm đích, tính route, route xong tự chạy
    function goToPick() {
        var c = navPage.pickPos

        selectDestination(c, qsTr("Selected location"))
        navPage.autoStart = true   // đặt SAU selectDestination (nó reset flag qua stopNavigation)
    }

    // ── VOICE NAVIGATION ──────────────────────────────────
    function reportVoice(info) {
        if (typeof navigationState !== "undefined")
            navigationState.reportVoice(info)
    }

    function consumeVoiceRequest() {
        var req = navigationState.takePendingRequest()

        if (!req.queries || req.queries.length === 0)
            return

        voiceQueries = req.queries
        voiceIdx = 0
        voiceNearest = req.nearest === true
        voiceSearching = true

        photon.limit = voiceNearest ? 10 : 5
        statusText.visible = false
        searchList.visible = false
        searchInput.text = req.name || req.queries[0]

        voiceSearchCurrent()
    }

    function voiceSearchCurrent() {
        photon.search(voiceQueries[voiceIdx],
                      navPage.currentPos.latitude,
                      navPage.currentPos.longitude)
    }

    // Có kết quả → đổ vào dropdown cho người dùng tự chạm chọn; rỗng → thử query kế
    function voiceResults(results) {
        if (results.length === 0) {
            voiceIdx++
            if (voiceIdx < voiceQueries.length) {
                voiceSearchCurrent()
                return
            }

            voiceSearching = false
            photon.limit = 5
            navPage.showStatus(qsTr("Location not found"), true, true)
            reportVoice({ found: false })
            return
        }

        voiceSearching = false
        photon.limit = 5

        var list = []
        for (var i = 0; i < results.length; i++)
            list.push(results[i])

        if (voiceNearest) {                      // "gần nhất": sắp theo khoảng cách tới xe
            var cp = navPage.currentPos
            list.sort(function(a, b) {
                return geoDist(cp.latitude, cp.longitude, a.lat, a.lon)
                     - geoDist(cp.latitude, cp.longitude, b.lat, b.lon)
            })
        }

        geocodeListModel.clear()
        for (var j = 0; j < Math.min(list.length, 5); j++)
            geocodeListModel.append(list[j])

        searchList.visible = true
        reportVoice({ found: true, count: geocodeListModel.count })
    }

    // Đến nơi: dừng, xoá đường đi + marker đích + thông tin maneuver
    function arriveAtDestination() {
        resetTrip()

        navPage.showStatus(qsTr("You have arrived"), false, true)

        navPage.zoomAnimating = true
        map.center = navPage.currentPos
        map.zoomLevel = 16
    }

    // Đẩy hướng dẫn hiện tại sang NavigationState để Home hiển thị.
    function publishGuidance() {
        if (typeof navigationState === "undefined")
            return

        navigationState.setGuidance(
            navPage.isNavigating,
            navPage.maneuverIcon,
            navPage.maneuverLabel,
            navPage.maneuverDistText,
            navPage.distanceText,
            navPage.timeText
        )
    }

    function updateEtaAndGuidance() {
        var ratio = routeTotalDist > 0
                    ? Math.max(0, (routeTotalDist - traveledDist) / routeTotalDist)
                    : 1.0
        var remMeters = routeMeters * ratio
        var etaSec

        if (canOnline && liveSpeedKmh >= 3)
            etaSec = remMeters / (liveSpeedKmh / 3.6)
        else
            etaSec = routeSeconds * ratio

        distanceText = formatDistance(remMeters)
        timeText = formatTime(etaSec)
        publishGuidance()
    }

    function formatDistance(meters) {
        if (meters < 1000)
            return Math.round(meters) + " m"

        return (meters / 1000).toFixed(1) + " km"
    }

    function formatTime(seconds) {
        var m = Math.ceil(seconds / 60)

        if (m < 60)
            return qsTr("%1 min").arg(m)

        var h = Math.floor(m / 60)
        var rem = m % 60

        return qsTr("%1h %2m").arg(h).arg(rem)
    }

    // ── MANEUVER HELPERS ──────────────────────────────────

    function clearRouteData() {
        traveledDist = 0
        lastDriveMs = 0

        drawPath = []
        routePathCoords = []
        trimMs = 0

        routeLat = []
        routeLon = []
        routeCum = []
        maneuvers = []
        routeTotalDist = 0
        routeMeters = 0
        routeSeconds = 0
        manPtr = 0
        maneuverDistText = ""
        maneuverLabel = ""
        maneuverIcon = ""
    }

    // Haversine (m)
    function geoDist(lat1, lon1, lat2, lon2) {
        var rad = Math.PI / 180
        var dLat = (lat2 - lat1) * rad
        var dLon = (lon2 - lon1) * rad
        var a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                Math.cos(lat1 * rad) * Math.cos(lat2 * rad) *
                Math.sin(dLon / 2) * Math.sin(dLon / 2)
        return 6371000 * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))
    }

    // Map RouteManeuver.direction (QGeoManeuver::InstructionDirection) → icon + label
    function maneuverInfo(dir, isArrive, raw) {
        if (isArrive)
            return { icon: "⚑", label: qsTr("You have arrived") }

        switch (dir) {
        case 1:  return { icon: "↑", label: qsTr("Go straight") }
        case 2:  return { icon: "↗", label: qsTr("Slight right") }
        case 3:  return { icon: "↗", label: qsTr("Turn slightly right") }
        case 4:  return { icon: "→", label: qsTr("Turn right") }
        case 5:  return { icon: "↘", label: qsTr("Sharp right") }
        case 6:  return { icon: "↷", label: qsTr("Make a U-turn") }
        case 7:  return { icon: "↶", label: qsTr("Make a U-turn") }
        case 8:  return { icon: "↙", label: qsTr("Sharp left") }
        case 9:  return { icon: "←", label: qsTr("Turn left") }
        case 10: return { icon: "↖", label: qsTr("Turn slightly left") }
        case 11: return { icon: "↖", label: qsTr("Slight left") }
        default:
            return { icon: "↑", label: (raw && raw.length > 0) ? raw : qsTr("Go straight") }
        }
    }

    // "500 m" / "1.2 km" – làm tròn cho dễ đọc
    function formatManeuverDistance(meters) {
        if (meters < 1000)
            return (Math.round(meters / 10) * 10) + " m"

        return (meters / 1000).toFixed(1) + " km"
    }

    // Gọi khi RouteModel Ready: cache path + lấy maneuver từ route.segments
    function buildRouteData(route) {
        var path = route.path
        var n = path.length

        if (n < 2) {
            clearRouteData()
            return
        }

        var lat = new Array(n)
        var lon = new Array(n)
        var cum = new Array(n)
        var coords = new Array(n)

        for (var i = 0; i < n; i++) {
            coords[i] = path[i]
            lat[i] = path[i].latitude
            lon[i] = path[i].longitude
        }

        cum[0] = 0
        for (i = 1; i < n; i++)
            cum[i] = cum[i - 1] + geoDist(lat[i - 1], lon[i - 1], lat[i], lon[i])

        // ── Maneuver: mỗi RouteSegment có 1 RouteManeuver
        var list = []
        var segs = route.segments
        var from = 0

        if (segs && segs.length > 0) {
            for (var s = 0; s < segs.length; s++) {
                var m = segs[s].maneuver

                if (!m || !m.valid)
                    continue

                var mp = m.position
                var mlat = mp.latitude
                var mlon = mp.longitude
                var cosLat = Math.cos(mlat * Math.PI / 180)

                var best = from
                var bestD = Infinity

                for (var k = from; k < n; k++) {
                    var dy = lat[k] - mlat
                    var dx = (lon[k] - mlon) * cosLat
                    var d2 = dy * dy + dx * dx

                    if (d2 < bestD) {
                        bestD = d2
                        best = k
                    }
                }

                from = best

                list.push({
                    idx: best,
                    dir: m.direction,
                    raw: m.instructionText,
                    arrive: false
                })
            }
        } else {
            console.log("NavigationPage: route.segments rỗng — không có maneuver từ routing engine")
        }

        if (list.length === 0 || list[list.length - 1].idx < n - 3)
            list.push({ idx: n - 1, dir: 0, raw: "", arrive: true })
        else
            list[list.length - 1].arrive = true

        console.log("NavigationPage: maneuvers =", list.length, " pathPoints =", n)

        routePathCoords = coords
        drawPath = coords
        trimMs = 0

        routeLat = lat
        routeLon = lon
        routeCum = cum
        routeTotalDist = cum[n - 1]
        routeMeters = route.distance
        routeSeconds = route.travelTime
        maneuvers = list
        manPtr = 0

        updateManeuver(0)
    }

    // Cập nhật maneuver tiếp theo theo quãng đường đã đi d (m, theo path)
    function updateManeuver(d) {
        if (maneuvers.length === 0)
            return

        while (manPtr < maneuvers.length - 1 &&
               routeCum[maneuvers[manPtr].idx] <= d)
            manPtr++

        var man = maneuvers[manPtr]
        var info = maneuverInfo(man.dir, man.arrive, man.raw)
        var dist = Math.max(0, routeCum[man.idx] - d)

        if (routeTotalDist > 0 && routeMeters > 0)
            dist = dist * routeMeters / routeTotalDist

        maneuverDistText = formatManeuverDistance(dist)
        maneuverLabel = info.label
        maneuverIcon = info.icon

        publishGuidance()
    }

    // d = quãng đường đã đi dọc path (m): cập nhật vị trí, km/phút còn lại, maneuver
    function updateProgress(d) {
        var n = routeCum.length

        if (n < 2 || routeTotalDist <= 0)
            return

        d = Math.max(0, Math.min(d, routeTotalDist))

        var lo = 0
        var hi = n - 1

        while (hi - lo > 1) {
            var mid = (lo + hi) >> 1

            if (routeCum[mid] <= d)
                lo = mid
            else
                hi = mid
        }

        var seg = routeCum[hi] - routeCum[lo]
        var t = seg > 0 ? (d - routeCum[lo]) / seg : 0

        currentPos = QtPositioning.coordinate(
            routeLat[lo] + (routeLat[hi] - routeLat[lo]) * t,
            routeLon[lo] + (routeLon[hi] - routeLon[lo]) * t
        )

        if (navPage.followVehicle)
            map.center = currentPos

        // Cắt đường xanh: chỉ vẽ từ xe tới đích (throttle ~300 ms trên Pi)
        var now = Date.now()
        if (now - trimMs >= 300 || d === 0 || d >= routeTotalDist) {
            trimMs = now
            drawPath = [currentPos].concat(routePathCoords.slice(hi))
        }

        updateEtaAndGuidance()
        updateManeuver(d)
    }
}
