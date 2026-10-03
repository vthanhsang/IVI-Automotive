import QtQuick
import QtQuick.Controls
import QtLocation
import QtPositioning
import theme
import "../components"
Item {
    id: navPage
    anchors.fill: parent

    // ── Properties ────────────────────────────────────────
    property var currentPos: QtPositioning.coordinate(16.02792, 108.2382) // Đà Nẵng
    property var destPos: QtPositioning.coordinate(0, 0)
    property bool hasRoute: false
    property bool isNavigating: false
    property real mockT: 0
    property string distanceText: ""
    property string timeText: ""
    property string destName: ""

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

    // ── OSM Plugin ────────────────────────────────────────
    //
    // Qt6: Không dùng PluginParameter ở đây.
    //
    Plugin {
        id: mapPlugin
        name: "osm"
    }

    // ── Custom Geocode ListModel ──────────────────────────
    ListModel {
        id: geocodeListModel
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
                }
                else if (status === RouteModel.Ready && count > 0) {
                    var route = get(0)
                    navPage.hasRoute     = true
                    navPage.distanceText = formatDistance(route.distance)
                    navPage.timeText     = formatTime(route.travelTime)
                    navPage.buildRouteData(route)   // ← maneuver + dữ liệu tiến độ
                    map.fitViewportToMapItems()
                }
                else if (status === RouteModel.Error) {
                    statusText.text    = "Route error: " + errorString
                    statusText.visible = true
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
        copyrightsVisible: false

        // Tắt gesture khi đang navigate để không bị lệch
        // gesture.enabled: !navPage.isNavigating

        // ── Route polyline
        MapPolyline {
            id: routeLine
            visible: navPage.hasRoute
            line.color: "#2F80ED"
            line.width: 6
            path: routeModel.count > 0
                  ? routeModel.get(0).path
                  : []
        }
        WheelHandler {
            onWheel: function(event) {
                map.zoomLevel += event.angleDelta.y / 120 * 0.5
                map.zoomLevel = Math.max(3, Math.min(map.zoomLevel, 19))
                event.accepted = true
            }
        }
        DragHandler {
            id: mapDragHandler

            target: null
            acceptedButtons: Qt.LeftButton

            property real lastX: 0
            property real lastY: 0

            onActiveChanged: {
                if (active) {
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

        // ── Route outline (shadow)
        MapPolyline {
            id: routeLineShadow
            visible: navPage.hasRoute
            line.color: "#1a4a8a"
            line.width: 10
            path: routeModel.count > 0
                  ? routeModel.get(0).path
                  : []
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

                // Pulse ring
                Rectangle {
                    id: pulseRing

                    width: 28
                    height: 28
                    radius: 14

                    color: "transparent"
                    border.color: "#2F80ED"
                    border.width: 2

                    anchors.centerIn: parent
                    opacity: 0

                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        running: true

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
                        running: true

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

                    color: "#2F80ED"
                    border.color: "#ffffff"
                    border.width: 2

                    anchors.centerIn: parent
                }
            }
        }

        // ── Destination marker
        MapQuickItem {
            id: destMarker

            coordinate: navPage.destPos
            visible: navPage.hasRoute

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
            color: "#fff"

            border.color: searchInput.activeFocus
                          ? "#2F80ED"
                          : "#1e2535"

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
            color: "#3a4560"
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

            color: "#000"
            font.pixelSize: 13

            clip: true
            selectByMouse: true

            Text {
                text: "Search destination..."
                color: "#2e3a52"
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
            color: "#3a4560"
            font.pixelSize: 20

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

            width: 52
            height: 32
            radius: 8

            color: "#2F80ED"

            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter

            Text {
                text: "Search"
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

        color: "#0c0f1a"

        border.color: "#1e2535"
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
                           ? "#1a2035"
                           : "transparent"
                }

                Rectangle {
                    width: parent.width - 20
                    height: 1

                    color: "#1a2030"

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
                        color: "#c8d0de"

                        font.pixelSize: 11

                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width

                        text: model.subText
                        color: "#3a4560"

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
                            QtPositioning.coordinate(
                                loc.lat,
                                loc.lon
                            ),
                            loc.mainText
                        )

                        searchList.visible = false
                    }
                }
            }
        }
    }

    // ── STATUS TEXT ───────────────────────────────────────
    Rectangle {
        id: statusText

        property string text: ""

        visible: false

        width: 300
        height: 36

        radius: 8

        color: "#0c0f1a"

        border.color: "#ef4444"
        border.width: 1

        anchors.top: maneuverCard.visible ? maneuverCard.bottom : searchBar.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter

        z: 98

        Text {
            text: parent.text

            color: "#ef4444"
            font.pixelSize: 11

            anchors.centerIn: parent
        }
    }

    // Tự ẩn thông báo "đã đến nơi"
    Timer {
        id: statusHideTimer
        interval: 4000
        onTriggered: statusText.visible = false
    }

    // ── NEXT MANEUVER BANNER ──────────────────────────────
    // Hiển thị dạng: "500 m → Rẽ trái"
    Rectangle {
        id: maneuverCard

        width: 400
        height: 64
        radius: 14

        visible: navPage.hasRoute && navPage.maneuverLabel.length > 0

        // #AARRGGBB — alpha 0x99 (~60%) để vẫn nhìn thấy map phía sau
        color: "#990c0f1a"

        border.color: "#33ffffff"
        border.width: 1

        anchors.top: searchBar.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter

        z: 60

        Rectangle {
            id: maneuverIconBg

            width: 44
            height: 44
            radius: 22

            color: "#990d2240"

            border.color: "#2F80ED66"
            border.width: 1

            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter

            Text {
                text: navPage.maneuverIcon

                color: "#2F80ED"

                font.pixelSize: 26
                font.bold: true

                anchors.centerIn: parent
            }
        }

        Text {
            anchors.left: maneuverIconBg.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter

            text: navPage.maneuverDistText + " → " + navPage.maneuverLabel

            color: "#ffffff"

            font.pixelSize: 18
            horizontalAlignment: Text.AlignHCenter
            font.bold: true

            elide: Text.ElideRight
        }
    }

    // ── ROUTE INFO CARD ───────────────────────────────────
    Rectangle {
        id: routeInfoCard

        width: 240
        height: infoColumn.implicitHeight + 28   // cao theo nội dung, nút không bị tràn ra ngoài

        visible: navPage.hasRoute

        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20

        anchors.left: parent.left
        anchors.leftMargin: 16

        radius: 14

        color: "#0c0f1a"

        border.color: "#1e2535"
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

            spacing: 6

            // Destination name
            Text {
                width: parent.width

                text: navPage.destName
                color: "#8a94a6"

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

                        color: "#c8d0de"

                        font.pixelSize: 22
                        font.bold: true
                    }

                    Text {
                        text: navPage.isNavigating ? "remaining" : "distance"

                        color: "#3a4560"

                        font.pixelSize: 9
                    }
                }

                Rectangle {
                    width: 1
                    height: 36

                    color: "#1e2535"
                }

                Column {
                    spacing: 2

                    Text {
                        text: navPage.timeText

                        color: "#c8d0de"

                        font.pixelSize: 22
                        font.bold: true
                    }

                    Text {
                        text: navPage.isNavigating ? "to arrive" : "est. time"

                        color: "#3a4560"

                        font.pixelSize: 9
                    }
                }
            }

            // Navigate / Stop button
            Rectangle {
                width: parent.width
                height: 28

                radius: 7

                color: navPage.isNavigating
                       ? "#2a1010"
                       : "#0d2240"

                border.color: navPage.isNavigating
                              ? "#ef444466"
                              : "#2F80ED66"

                border.width: 1

                visible: navPage.hasRoute

                Text {
                    text: navPage.isNavigating
                          ? "■ Stop navigation"
                          : (mockDriveAnim.paused
                             ? "▶ Resume navigation"
                             : "▶ Start navigation")

                    color: navPage.isNavigating
                           ? "#ef4444"
                           : "#2F80ED"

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

    // ── MOCK NAVIGATION ANIMATION ─────────────────────────
    NumberAnimation {
        id: mockDriveAnim

        target: navPage
        property: "mockT"

        from: 0
        to: 1

        duration: 60000
        easing.type: Easing.Linear

        onStopped: {
            // Chỉ coi là "đến nơi" khi chạy hết, không phải do bấm Stop
            if (navPage.isNavigating && navPage.mockT >= 0.999)
                navPage.arriveAtDestination()
        }
    }

    onMockTChanged: {
        if (!isNavigating || routeTotalDist <= 0)
            return

        updateProgress(mockT * routeTotalDist)
    }

    // ── ZOOM BUTTONS ──────────────────────────────────────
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

            color: "#0c0f1a"
            border.color: "#1e2535"
            border.width: 1

            Text {
                text: "+"
                color: "#c8d0de"

                font.pixelSize: 28
                font.bold: true

                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent

                onClicked: {
                    map.zoomLevel =
                        Math.min(map.zoomLevel + 1, 19)
                }
            }
        }

        // Zoom out
        Rectangle {
            width: 52
            height: 52
            radius: 10

            color: "#0c0f1a"
            border.color: "#1e2535"
            border.width: 1

            Text {
                text: "−"
                color: "#c8d0de"

                font.pixelSize: 28
                font.bold: true

                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent

                onClicked: {
                    map.zoomLevel =
                        Math.max(map.zoomLevel - 1, 3)
                }
            }
        }

        // Center on current position
        Rectangle {
            width: 52
            height: 52
            radius: 10

            color: "#0c0f1a"
            border.color: "#1e2535"
            border.width: 1

            Text {
                text: "◎"
                color: "#2F80ED"

                font.pixelSize: 24
                font.bold: true

                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent

                onClicked: {
                    map.center = navPage.currentPos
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

    function doSearch() {
        var q = searchInput.text.trim()

        if (q.length === 0)
            return

        statusText.visible = false
        searchList.visible = false

        geocodeListModel.clear()

        var req = new XMLHttpRequest()

        // HTTP-only (thiết bị không có SSL)
        var url =
            "http://nominatim.openstreetmap.org/search" +
            "?format=json" +
            "&addressdetails=1" +
            "&limit=5" +
            "&q=" +
            encodeURIComponent(q)

        req.open("GET", url)

        req.setRequestHeader(
            "User-Agent",
            "IVIScreen/1.0 (QtLocation HTTP Fix)"
        )

        req.onreadystatechange = function() {
            if (req.readyState === XMLHttpRequest.DONE) {

                if (req.status === 200) {

                    var resp = JSON.parse(req.responseText)

                    if (resp.length > 0) {

                        for (var i = 0; i < resp.length; i++) {

                            var item = resp[i]
                            var addr = item.address || {}

                            var mainName =
                                item.name ||
                                item.display_name ||
                                ""

                            var subName = ""

                            if (
                                item.display_name &&
                                item.display_name !== mainName
                            ) {
                                subName = item.display_name
                            } else if (addr.country) {
                                subName = addr.country
                            }

                            geocodeListModel.append({
                                "mainText": mainName,
                                "subText": subName,
                                "lat": parseFloat(item.lat),
                                "lon": parseFloat(item.lon)
                            })
                        }

                        searchList.visible = true

                    } else {

                        statusText.text = "No results found"
                        statusText.visible = true
                    }

                } else {

                    statusText.text =
                        "Geocode error: " + req.status

                    statusText.visible = true
                }
            }
        }

        req.send()
    }

    function selectDestination(coord, name) {
        // Đang dẫn đường mà chọn đích mới → dừng dẫn đường cũ
        if (navPage.isNavigating)
            stopNavigation()

        navPage.destPos  = coord
        navPage.destName = name
        searchInput.text = name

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

        if (mockDriveAnim.paused) {
            // Đang dừng giữa đường → đi tiếp từ vị trí hiện tại
            mockDriveAnim.resume()
        } else {
            navPage.manPtr = 0
            navPage.mockT = 0
            mockDriveAnim.restart()
        }
    }

    function stopNavigation() {
        navPage.isNavigating = false

        // pause (không stop) để giữ nguyên mockT / vị trí / maneuver
        if (mockDriveAnim.running)
            mockDriveAnim.pause()

        map.center = navPage.currentPos
        map.zoomLevel = 14
    }

    // Đến nơi: dừng, xoá đường đi + marker đích + thông tin maneuver
    function arriveAtDestination() {
        navPage.isNavigating = false
        mockDriveAnim.stop()

        navPage.hasRoute = false
        routeModel.reset()
        clearRouteData()

        navPage.destName = ""
        navPage.distanceText = ""
        navPage.timeText = ""

        // Xoá text tìm kiếm (onTextChanged sẽ ẩn statusText) rồi mới hiện thông báo
        searchInput.text = ""
        searchList.visible = false

        statusText.text = "You have arrived"
        statusText.visible = true
        statusHideTimer.restart()

        map.center = navPage.currentPos
        map.zoomLevel = 16
    }

    function formatDistance(meters) {
        if (meters < 1000)
            return Math.round(meters) + " m"

        return (meters / 1000).toFixed(1) + " km"
    }

    function formatTime(seconds) {
        var m = Math.ceil(seconds / 60)

        if (m < 60)
            return m + " min"

        var h = Math.floor(m / 60)
        var rem = m % 60

        return h + "h " + rem + "m"
    }

    // ── MANEUVER HELPERS ──────────────────────────────────

    function clearRouteData() {
        // Route mới / đã đến nơi → bỏ trạng thái pause, lần Start sau sẽ chạy từ đầu route mới
        mockDriveAnim.stop()
        mockT = 0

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

    // Map RouteManeuver.direction (QGeoManeuver::InstructionDirection) → icon + tiếng Việt
    // 0 NoDirection, 1 Forward, 2 BearRight, 3 LightRight, 4 Right, 5 HardRight,
    // 6 UTurnRight, 7 UTurnLeft, 8 HardLeft, 9 Left, 10 LightLeft, 11 BearLeft
    function maneuverInfo(dir, isArrive, raw) {
        if (isArrive)
            return { icon: "⚑", label: "Đến nơi" }

        switch (dir) {
        case 1:  return { icon: "↑", label: "Đi thẳng" }
        case 2:  return { icon: "↗", label: "Chếch phải" }
        case 3:  return { icon: "↗", label: "Rẽ nhẹ phải" }
        case 4:  return { icon: "→", label: "Rẽ phải" }
        case 5:  return { icon: "↘", label: "Rẽ gấp phải" }
        case 6:  return { icon: "↷", label: "Quay đầu" }
        case 7:  return { icon: "↶", label: "Quay đầu" }
        case 8:  return { icon: "↙", label: "Rẽ gấp trái" }
        case 9:  return { icon: "←", label: "Rẽ trái" }
        case 10: return { icon: "↖", label: "Rẽ nhẹ trái" }
        case 11: return { icon: "↖", label: "Chếch trái" }
        default:
            // Rotary/merge... engine không có hướng → dùng text gốc của engine
            return { icon: "↑", label: (raw && raw.length > 0) ? raw : "Đi thẳng" }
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

        for (var i = 0; i < n; i++) {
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

                // Tìm điểm path gần vị trí maneuver nhất, chỉ tìm tiến về phía trước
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

        // Maneuver cuối = đến nơi
        if (list.length === 0 || list[list.length - 1].idx < n - 3)
            list.push({ idx: n - 1, dir: 0, raw: "", arrive: true })
        else
            list[list.length - 1].arrive = true

        console.log("NavigationPage: maneuvers =", list.length, " pathPoints =", n)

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

        // Bỏ qua các maneuver đã đi qua (kể cả maneuver "depart" ở đầu path)
        while (manPtr < maneuvers.length - 1 &&
               routeCum[maneuvers[manPtr].idx] <= d)
            manPtr++

        var man = maneuvers[manPtr]
        var info = maneuverInfo(man.dir, man.arrive, man.raw)
        var dist = Math.max(0, routeCum[man.idx] - d)

        // Quãng đường path → mét thực tế của routing engine
        if (routeTotalDist > 0 && routeMeters > 0)
            dist = dist * routeMeters / routeTotalDist

        maneuverDistText = formatManeuverDistance(dist)
        maneuverLabel = info.label
        maneuverIcon = info.icon
    }

    // d = quãng đường đã đi dọc path (m): cập nhật vị trí, km/phút còn lại, maneuver
    function updateProgress(d) {
        var n = routeCum.length

        if (n < 2 || routeTotalDist <= 0)
            return

        d = Math.max(0, Math.min(d, routeTotalDist))

        // Binary search: lo là điểm path cuối cùng có cum <= d
        var lo = 0
        var hi = n - 1

        while (hi - lo > 1) {
            var mid = (lo + hi) >> 1

            if (routeCum[mid] <= d)
                lo = mid
            else
                hi = mid
        }

        // Nội suy vị trí giữa 2 điểm → xe chạy mượt
        var seg = routeCum[hi] - routeCum[lo]
        var t = seg > 0 ? (d - routeCum[lo]) / seg : 0

        currentPos = QtPositioning.coordinate(
            routeLat[lo] + (routeLat[hi] - routeLat[lo]) * t,
            routeLon[lo] + (routeLon[hi] - routeLon[lo]) * t
        )
        map.center = currentPos

        // Km + phút còn lại
        var ratio = (routeTotalDist - d) / routeTotalDist

        distanceText = formatDistance(routeMeters * ratio)
        timeText = formatTime(routeSeconds * ratio)

        updateManeuver(d)
    }
}
