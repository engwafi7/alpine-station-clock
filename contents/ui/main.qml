import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    preferredRepresentation: fullRepresentation

    fullRepresentation: Item {

        Layout.minimumWidth: 32
        Layout.minimumHeight: 32
        Layout.preferredWidth: 180
        Layout.preferredHeight: 180

        Canvas {
            id: clock

            anchors.centerIn: parent

            width: Math.min(parent.width, parent.height)
            height: width

            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            Timer {
                interval: 33
                running: clock.visible
                repeat: true
                onTriggered: clock.requestPaint()
            }

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()

                var size = Math.min(width, height)
                var scale = size / 1000

                ctx.save()
                ctx.translate(width / 2, height / 2)
                ctx.scale(scale, scale)

                var tau = Math.PI * 2

                function circle(r, color) {
                    ctx.beginPath()
                    ctx.arc(0, 0, r, 0, tau)
                    ctx.fillStyle = color
                    ctx.fill()
                }

                // Metallic frame

                var frame = ctx.createLinearGradient(
                    -450, -450, 450, 450
                )

                frame.addColorStop(0, "#b5b5b5")
                frame.addColorStop(0.2, "#f5f5f5")
                frame.addColorStop(0.5, "#e8e8e8")
                frame.addColorStop(0.75, "#cccccc")
                frame.addColorStop(1, "#fafafa")

                circle(496, frame)
                circle(490, "#eeeeee")
                circle(482, frame)
                circle(464, "#c4c4c4")
                circle(453, "#777777")

                // Clock face

                var face = ctx.createRadialGradient(
                    0, 0, 270,
                    0, 0, 450
                )

                face.addColorStop(0, "#ffffff")
                face.addColorStop(0.9, "#fefefe")
                face.addColorStop(1, "#e6e6e6")

                circle(451, "#ffffff")
                circle(450, face)

                // Markers

                for (var i = 0; i < 60; i++) {

                    ctx.save()
                    ctx.rotate(i * Math.PI / 30)
                    ctx.fillStyle = "#181818"

                    if (i % 5 === 0)
                        ctx.fillRect(-15, -425, 30, 104)
                    else
                        ctx.fillRect(-6, -425, 12, 30)

                    ctx.restore()
                }

                // Current local time

                var now = new Date()

                var hours = now.getHours() % 12
                var minutes = now.getMinutes()
                var seconds = now.getSeconds()
                              + now.getMilliseconds() / 1000

                function hand(angle, length, w, tail) {

                    ctx.save()
                    ctx.rotate(angle)

                    ctx.shadowColor = "#55000000"
                    ctx.shadowBlur = 12
                    ctx.shadowOffsetX = 6
                    ctx.shadowOffsetY = 9

                    ctx.fillStyle = "#171717"

                    ctx.fillRect(
                        -w / 2, -length,
                        w, length + tail
                    )

                    ctx.restore()
                }

                // Hour hand

                hand(
                    (hours + minutes / 60) * Math.PI / 6,
                    280, 49, 104
                )

                // Minute hand

                hand(
                    minutes * Math.PI / 30,
                    418, 37, 105
                )

                // Second hand with minute-boundary pause

                ctx.save()

                ctx.rotate(
                    Math.min(seconds / 58, 1) * tau
                )

                ctx.fillStyle = "#c5232c"
                ctx.fillRect(-6, -286, 12, 422)

                ctx.beginPath()
                ctx.arc(0, -286, 34, 0, tau)
                ctx.fill()

                ctx.restore()

                // Center pivot

                circle(16, "#ad2026")
                circle(12, "#c92a31")

                ctx.restore()
            }
        }
    }
}
