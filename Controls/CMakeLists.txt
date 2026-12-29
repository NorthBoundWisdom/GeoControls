set_source_files_properties(ControlState.qml Fonts.qml Theme.qml ToolTipConfig.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_add_library(GeoControlsControls STATIC)
set_target_properties(GeoControlsControls PROPERTIES
    AUTOMOC ON
    AUTORCC ON
    EXPORT_NAME Controls
)

qt_add_qml_module(GeoControlsControls
    URI GeoControls
    VERSION 1.0
    RESOURCE_PREFIX /
    OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/GeoControls"
    OUTPUT_TARGETS GEOCONTROLS_CONTROLS_QML_EXTRA_TARGETS
    NO_PLUGIN
        QML_FILES
        Badge.qml
        Breadcrumb.qml
        ChartLine.qml
        ChartPie.qml
        ChartScatter.qml
        Chip.qml
        ColorPicker.qml
        ColorTabBar.qml
        ColorTabButton.qml
        ConfirmationButtons.qml
        ControlState.qml
        CustomScrollBar.qml
        CustomScrollView.qml
        CustomTextArea.qml
        CustomProgressBar.qml
        CustomPopup.qml
        CustomDialog.qml
        CustomMenuItem.qml
        CustomMenu.qml
        CustomMenuBar.qml
        CustomToolBar.qml
        CustomToolSeparator.qml
        CustomPane.qml
        CustomItemDelegate.qml
        CustomFileDialog.qml
        CustomFolderDialog.qml
        CustomFrame.qml
        CustomAxisSwitcher.qml
        CustomBinarySwitch.qml
        CustomButton.qml
        CustomBusyIndicator.qml
        CustomDrawer.qml
        CustomMenuSeparator.qml
        CustomScrollIndicator.qml
        CustomSplitView.qml
        CustomChart.qml
        CustomCheckBox.qml
        CustomColorPicker.qml
        CustomComboBox.qml
        CustomEditPanel.qml
        CustomGroupBox.qml
        CustomIconActionButton.qml
        CustomLabel.qml
        CustomMatrixInput.qml
        CustomPanelCheckButton.qml
        CustomPanelDisclosureButton.qml
        CustomPanelGlyphButton.qml
        CustomPanelIconButton.qml
        CustomPlusMinusControl.qml
        CustomRadioButton.qml
        CustomRangeSlider.qml
        CustomRectangle.qml
        CustomSlider.qml
        CropOverlay.qml
        HueSlider.qml
        CustomSpinBox.qml
        CustomSwitch.qml
        CustomTabBar.qml
        CustomTabBarEven.qml
        CustomTabButton.qml
        CustomTextField.qml
        CustomToolButton.qml
        CustomToolTip.qml
        CustomVector3SpinBox.qml
        DataGrid.qml
        DatePicker.qml
        DialogSurface.qml
        DialogHeading.qml
        DialogActionButton.qml
        DialogShell.qml
        EqualActionButtonRow.qml
        Expander.qml
        ExtendLine.qml
        Fonts.qml
        InfoBar.qml
        ListTile.qml
        MessageDialog.qml
        NavigationView.qml
        Pagination.qml
        QmlExportImageOptionsDialogPage.qml
        QmlFileDialogPage.qml
        QmlInputDialogPage.qml
        QmlKeyValueDialogPage.qml
        QmlListDialogPage.qml
        RButtonMenu.qml
        RatingControl.qml
        ScrollablePage.qml
        SearchField.qml
        SelectionBox.qml
        SegmentedButton.qml
        SegmentedControl.qml
        SliderWithPresets.qml
        TabView.qml
        Theme.qml
        TimePicker.qml
        ToolTipConfig.qml
        TreeDataGrid.qml
        TwoSideSpinBox.qml
    SOURCES
        QmlExportImageOptionsDialog.cpp
        QmlExportImageOptionsDialog.h
        QmlFileDialog.cpp
        QmlFileDialog.h
        QmlInputDialog.cpp
        QmlInputDialog.h
        QmlKeyValueDialog.cpp
        QmlKeyValueDialog.h
        QmlListDialog.cpp
        QmlListDialog.h
        QmlMessageBox.cpp
        QmlMessageBox.h
        ThemeHelper.cpp
        ThemeHelper.h
        Vector3SpinBoxWrapper.cpp
        Vector3SpinBoxWrapper.h
)

target_include_directories(GeoControlsControls
PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/..>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/GeoControls>
)

target_sources(GeoControlsControls
PRIVATE
    icons.qrc
)

target_link_libraries(GeoControlsControls
PUBLIC
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::QuickDialogs2
    Qt6::Svg
)

if(APPLE)
    enable_language(OBJCXX)
    target_sources(GeoControlsControls PRIVATE QmlFileDialog_mac.mm)
    set_source_files_properties(QmlFileDialog_mac.mm PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
    set_target_properties(GeoControlsControls PROPERTIES OBJCXX_STANDARD 20 OBJCXX_STANDARD_REQUIRED YES)
    target_link_libraries(GeoControlsControls PUBLIC
        "-framework AppKit"
        "-framework UniformTypeIdentifiers"
    )
endif()

if(GEOCONTROLS_INSTALL_SDK)
    install(
        DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}/
        DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/GeoControls/Controls
        FILES_MATCHING PATTERN "*.h"
    )
endif()

set(GEOCONTROLS_EXPORT_TARGETS
    GeoControlsControls
    ${GEOCONTROLS_CONTROLS_QML_EXTRA_TARGETS}
    PARENT_SCOPE
)
