package de.robv.android.xposed;

/** 编译期桩：运行时由 LSPosed 的 framework 提供真实实现。 */
public interface IXposedHookLoadPackage {
    void handleLoadPackage(de.robv.android.xposed.callbacks.XC_LoadPackage.LoadPackageParam lpparam)
            throws Throwable;
}
