import QtQuick
import GeoControls 1.0

Item {
    id: root
    objectName: "qmlFileDialogPage"

    property Window hostWindow: null
    property string dialogTitle: qsTr("Select File")
    property var nameFilters: []
    property int initialNameFilterIndex: 0
    property string dialogMode: "open" // "open", "save", "openFiles"
    property url currentFolder: ""
    property url initialSelectedFile: ""

    signal fileAccepted(string filePath, string selectedFilter, var filePaths)
    signal fileRejected

    CustomFileDialog {
        id: fileDialog
        // Avoid attaching a native macOS sheet to the OpenGL view.
        modality: Qt.ApplicationModal
        parentWindow: Qt.platform.os === "osx" ? null : root.hostWindow
        title: root.dialogTitle
        nameFilters: root.nameFilters
        selectedNameFilter.index: root.initialNameFilterIndex
        currentFolder: root.currentFolder
        fileMode: root.dialogMode === "save" ? CustomFileDialog.SaveFile : root.dialogMode === "openFiles" ? CustomFileDialog.OpenFiles : CustomFileDialog.OpenFile
        Binding {
            target: fileDialog
            property: "currentFile"
            value: root.initialSelectedFile
            when: root.dialogMode === "save" && root.initialSelectedFile.toString() !== ""
        }

        onAccepted: {
            const files = []
            if (fileMode === CustomFileDialog.OpenFiles) {
                for (let i = 0; i < selectedFiles.length; ++i) {
                    files.push(String(selectedFiles[i]))
                }
            } else if (selectedFile) {
                files.push(String(selectedFile))
            }
            try {
                const filter = root.selectedFilterText()
                root.fileAccepted(files.length > 0 ? files[0] : "", filter, files)
            } catch (error) {
                root.fileRejected()
                throw error
            }
        }

        onRejected: {
            root.fileRejected()
        }
    }

    function selectedFilterText() {
        if (!root.nameFilters || root.nameFilters.length === 0)
            return ""
        const index = fileDialog.selectedNameFilter.index
        if (index < 0 || index >= root.nameFilters.length)
            throw new Error("File dialog returned an invalid name filter index: " + index)
        return root.nameFilters[index]
    }

    function openDialog() {
        fileDialog.open()
    }
}
