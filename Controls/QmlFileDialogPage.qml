import QtQuick 2.15
import GeoControls 1.0

Item {
    id: root
    objectName: "qmlFileDialogPage"

    property string dialogTitle: qsTr("Select File")
    property var nameFilters: []
    property int initialNameFilterIndex: 0
    property string dialogMode: "open" // "open", "save", "openFiles"
    property url currentFolder: ""
    property url initialSelectedFile: ""

    signal fileAccepted(string filePath, string selectedFilter, var filePaths)
    signal fileRejected
    signal dialogClosed

    CustomFileDialog {
        id: fileDialog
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
            var files = []
            if (fileMode === CustomFileDialog.OpenFiles) {
                for (var i = 0; i < selectedFiles.length; ++i) {
                    files.push(toLocalFile(selectedFiles[i]))
                }
            } else if (selectedFile) {
                files.push(toLocalFile(selectedFile))
            }
            root.fileAccepted(files.length > 0 ? files[0] : "", selectedFilterText(), files)
            fileDialog.close()
        }

        onRejected: {
            root.fileRejected()
            fileDialog.close()
        }

        onVisibleChanged: {
            if (!visible) {
                root.dialogClosed()
            }
        }
    }

    function toLocalFile(urlValue) {
        if (urlValue === undefined || urlValue === null)
            return ""
        if (typeof urlValue === "string") {
            return urlValue.startsWith("file://") ? Qt.urlToLocalFile(urlValue) : urlValue
        }
        if (urlValue.toLocalFile)
            return urlValue.toLocalFile()
        return String(urlValue)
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

    function closeDialog() {
        fileDialog.close()
    }
}
