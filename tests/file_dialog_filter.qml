import QtQuick
import "../Controls" as Controls

Item {
    Controls.QmlFileDialogPage {
        id: page
        nameFilters: ["Database (*.rptxt *.rpbin)", "Point Cloud (*.ply *.pcd *.txt)", "Mesh (*.ply *.stl)"]
        initialNameFilterIndex: 1
    }
    Component.onCompleted: Qt.callLater(function () {
        try {
            if (page.selectedFilterText() !== "Point Cloud (*.ply *.pcd *.txt)")
                throw new Error("Initial point-cloud filter was not selected")
            page.initialNameFilterIndex = 2
            if (page.selectedFilterText() !== "Mesh (*.ply *.stl)")
                throw new Error("Mesh filter lost its identity with overlapping PLY suffix")
            page.initialNameFilterIndex = 0
            if (page.selectedFilterText() !== "Database (*.rptxt *.rpbin)")
                throw new Error("Database filter did not round trip")
            page.nameFilters = []
            if (page.selectedFilterText() !== "")
                throw new Error("Expected empty filter")
            console.log("PASS: point cloud, overlapping PLY mesh, database filter identity")
            Qt.exit(0)
        } catch (error) {
            console.error(error)
            Qt.exit(1)
        }
    })
}
