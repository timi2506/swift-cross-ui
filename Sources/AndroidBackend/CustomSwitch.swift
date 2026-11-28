import AndroidKit
import SwiftJava

@JavaClass(
    "dev.swiftcrossui.androidbackend.CustomSwitch",
    extends: AndroidKit.CompoundButton.self
)
class CustomSwitch: AndroidKit.CompoundButton {
    @JavaMethod
    @_nonoverride convenience init(
        _ activity: Activity?,
        environment: JNIEnvironment? = nil
    )

    @JavaMethod
    func applyMaterialStyle(_ isDarkMode: Bool)
}
