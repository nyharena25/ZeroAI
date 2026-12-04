//! Build script registering the `org.zeroos.zeroai.app` QML module and cxx-qt bridge.

use cxx_qt_build::{CxxQtBuilder, QmlModule};

fn main() {
    CxxQtBuilder::new_qml_module(QmlModule::new("org.zeroos.zeroai.app").qml_files([
        "qml/Theme.qml",
        "qml/Icon.qml",
        "qml/Card.qml",
        "qml/StageBadge.qml",
        "qml/ActionButton.qml",
        "qml/NavItem.qml",
        "qml/SectionLabel.qml",
        "qml/InfoRow.qml",
        "qml/PageFrame.qml",
        "qml/PanelSection.qml",
        "qml/SwitchRow.qml",
        "qml/ArtifactStore.qml",
        "qml/ArtifactPanel.qml",
        "qml/Sidebar.qml",
        "qml/TopBar.qml",
        "qml/ChatView.qml",
        "qml/CodeView.qml",
        "qml/StudioView.qml",
        "qml/BrowserView.qml",
        "qml/TalkView.qml",
        "qml/SidebarViews.qml",
        "qml/Inspector.qml",
        "qml/MiniBody.qml",
        "qml/Main.qml",
    ]))
    .files(["src/bridge.rs"])
    .build();
}
