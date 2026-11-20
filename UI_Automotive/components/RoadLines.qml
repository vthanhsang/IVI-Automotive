import QtQuick
import QtQuick.Shapes

Item {
    id: root
    clip: true

    // ---- Điều khiển ----
    property real speed: 80          // km/h, 0 = đứng yên
    property bool running: true

    // ---- Hiệu chỉnh theo ảnh nền (tỉ lệ 0..1) ----
    property real horizonY: 0.54       // độ cao đường chân trời
    property real vanishX: 0.495       // điểm tụ theo chiều ngang
    property real roadHalfWidth: 0.95  // nửa bề rộng mặt đường ở đáy (so với width)
    property var  lanes: [-0.5, 0.5]   // vị trí vạch: -1 = mép trái, +1 = mép phải

    // ---- Hình dạng vạch ----
    property int  dashCount: 10
    property real zNear: 0.7           // <1 để vạch chạy lố khỏi đáy rồi mới biến mất
    property real zFar: 14
    property real dashLen: 0.6
    property real dashHalfW: 0.012
    property color dashColor: "#dddddd"

    property real phase: 0

    FrameAnimation {
        running: root.running && root.speed > 0
        onTriggered: root.phase = (root.phase + frameTime * root.speed / 80 * 1.2) % 1
    }

    function px(u, s) {
        return root.width * (root.vanishX + u * root.roadHalfWidth * s)
    }
    function py(s) {
        return root.height * (root.horizonY + (1 - root.horizonY) * s)
    }

    Repeater {
        model: root.lanes

        delegate: Item {
            id: laneItem
            anchors.fill: parent
            property real laneU: modelData

            Repeater {
                model: root.dashCount

                delegate: Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.GeometryRenderer

                    property real frac: ((index + 1 - root.phase) / root.dashCount) % 1
                    property real z0: root.zNear + frac * (root.zFar - root.zNear)
                    property real z1: z0 + root.dashLen
                    property real s0: 1 / z0   // đầu gần camera
                    property real s1: 1 / z1   // đầu xa

                    opacity: Math.min(1, s1 * 8) * 0.75

                    ShapePath {
                        fillColor: root.dashColor
                        strokeColor: "transparent"
                        startX: root.px(laneItem.laneU - root.dashHalfW, s0)
                        startY: root.py(s0)
                        PathLine { x: root.px(laneItem.laneU + root.dashHalfW, s0); y: root.py(s0) }
                        PathLine { x: root.px(laneItem.laneU + root.dashHalfW, s1); y: root.py(s1) }
                        PathLine { x: root.px(laneItem.laneU - root.dashHalfW, s1); y: root.py(s1) }
                    }
                }
            }
        }
    }
}