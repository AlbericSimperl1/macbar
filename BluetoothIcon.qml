// BluetoothIcon.qml - bar icon: always the bluetooth logo, dimmed when the adapter is off
import QtQuick
import Quickshell.Bluetooth

PanelIcon {
    panel: "bluetooth"
    textLabel: "bt"
    icon: "bluetooth"
    dim: !Bluetooth.defaultAdapter || !Bluetooth.defaultAdapter.enabled
}
