package airdrop.haotian.chooser;

import java.util.List;

import de.robv.android.xposed.IXposedHookLoadPackage;
import de.robv.android.xposed.XC_MethodHook;
import de.robv.android.xposed.XposedBridge;
import de.robv.android.xposed.XposedHelpers;
import de.robv.android.xposed.callbacks.XC_LoadPackage;

/**
 * MIUI/HyperOS share panel fix (haotian, Android 17).
 *
 * When the MIUI chooser was launched from the Gallery ("gallery shareousel"),
 * clicking a target does not start it directly: the chooser calls
 * ChooserActivityStubImpl.checkStartGalleryActivity(), which hands the files
 * to com.miui.gallery's GallerySystemShareDialogActivity.  For the MiShare
 * package that path ends in MiShare's TransActivity (START_TAP_SHARE_SERVICE,
 * a Xiaomi tap-share entry) and nothing happens for the AirDrop entry.
 *
 * This hook intercepts checkStartGalleryActivity(): if the clicked target is
 * the AirDrop trampoline (com.xiaomi.sharop.AirDropShareTrampolineActivity),
 * it runs the chooser's normal target selection instead of the gallery
 * hand-off, which opens AirDropShareDialogActivity as usual.
 */
public class Hook implements IXposedHookLoadPackage {
    private static final String TARGET_PKG = "com.android.intentresolver";
    private static final String STUB = "com.android.intentresolver.ChooserActivityStubImpl";
    private static final String AIRDROP_ACTIVITY = "AirDropShareTrampolineActivity";
    private static final String LOG = "AirDropChooserFix";

    @Override
    public void handleLoadPackage(XC_LoadPackage.LoadPackageParam lp) {
        if (lp == null || !TARGET_PKG.equals(lp.packageName)) {
            return;
        }
        try {
            Class<?> stub = XposedHelpers.findClass(STUB, lp.classLoader);
            XposedHelpers.findAndHookMethod(stub, "checkStartGalleryActivity",
                    int.class, String.class, List.class, new XC_MethodHook() {
                        @Override
                        protected void beforeHookedMethod(MethodHookParam param) {
                            try {
                                Object self = param.thisObject;
                                Object target = XposedHelpers.getObjectField(self, "mTargetInfo");
                                if (target == null) {
                                    return;
                                }
                                Object ri = XposedHelpers.callMethod(target, "getResolveInfo");
                                if (ri == null) {
                                    return;
                                }
                                Object ai = XposedHelpers.getObjectField(ri, "activityInfo");
                                if (ai == null) {
                                    return;
                                }
                                String name = (String) XposedHelpers.getObjectField(ai, "name");
                                if (name == null || !name.endsWith(AIRDROP_ACTIVITY)) {
                                    return;
                                }
                                Object chooser = XposedHelpers.getObjectField(self, "mChooserActivity");
                                if (chooser == null) {
                                    return;
                                }
                                Object ok = XposedHelpers.callMethod(chooser,
                                        "onTargetSelected", target);
                                XposedBridge.log(LOG + ": " + name + " -> onTargetSelected=" + ok);
                                if (Boolean.TRUE.equals(ok)) {
                                    XposedHelpers.callMethod(chooser, "finish");
                                }
                                // Skip the gallery hand-off that ends in TransActivity.
                                param.setResult(null);
                            } catch (Throwable t) {
                                XposedBridge.log(LOG + ": hook error: " + t);
                            }
                        }
                    });
            XposedBridge.log(LOG + ": hooked " + STUB + ".checkStartGalleryActivity");
        } catch (Throwable t) {
            XposedBridge.log(LOG + ": hook failed: " + t);
        }
    }
}
