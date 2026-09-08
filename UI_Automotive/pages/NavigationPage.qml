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
                }
                else if (status === RouteModel.Ready && count > 0) {
                    var route = get(0)
                    navPage.hasRoute     = true
                    navPage.distanceText = formatDistance(route.distance)
                    navPage.timeText     = formatTime(route.travelTime)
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
            font.pixelSize: 12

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

        anchors.top: searchBar.bottom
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

    // ── ROUTE INFO CARD ───────────────────────────────────
    Rectangle {
        id: routeInfoCard

        width: 220
        height: navPage.isNavigating ? 110 : 80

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
            anchors.fill: parent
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
                        text: "distance"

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
                        text: "est. time"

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
                          : "▶ Start navigation"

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
            if (navPage.isNavigating) {
                navPage.isNavigating = false

                statusText.text = "Arrived at destination!"
                statusText.visible = true
            }
        }
    }

    onMockTChanged: {
        if (!isNavigating || routeModel.count === 0)
            return

        var path = routeModel.get(0).path

        if (path.length < 2)
            return

        var idx = Math.min(
            Math.floor(mockT * (path.length - 1)),
            path.length - 2
        )

        currentPos = path[idx]
        map.center = currentPos
    }

    // ── ZOOM BUTTONS ──────────────────────────────────────
    Column {
        spacing: 6

        anchors.right: parent.right
        anchors.rightMargin: 16

        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20

        z: 50

        // Zoom in
        Rectangle {
            width: 36
            height: 36
            radius: 8

            color: "#0c0f1a"

            border.color: "#1e2535"
            border.width: 1

            Text {
                text: "+"
                color: "#c8d0de"

                font.pixelSize: 20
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
            width: 36
            height: 36
            radius: 8

            color: "#0c0f1a"

            border.color: "#1e2535"
            border.width: 1

            Text {
                text: "−"
                color: "#c8d0de"

                font.pixelSize: 20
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

        // Center on current pos
        Rectangle {
            width: 36
            height: 36
            radius: 8

            color: "#0c0f1a"

            border.color: "#1e2535"
            border.width: 1

            Text {
                text: "◎"
                color: "#2F80ED"

                font.pixelSize: 16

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

        // Dùng HTTP theo code hiện tại
        var url =
            "https://nominatim.openstreetmap.org/search" +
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
        navPage.destPos  = coord
        navPage.destName = name
        searchInput.text = name

        // 1. Ẩn route cũ ngay lập tức
        navPage.hasRoute = false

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
        navPage.mockT = 0

        mockDriveAnim.restart()
    }

    function stopNavigation() {
        navPage.isNavigating = false

        mockDriveAnim.stop()

        map.center = navPage.currentPos
        map.zoomLevel = 14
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
}