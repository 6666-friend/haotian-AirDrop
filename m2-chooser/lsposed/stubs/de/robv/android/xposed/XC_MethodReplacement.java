package de.robv.android.xposed;

public class XC_MethodReplacement extends XC_MethodHook {
    @Override
    protected void beforeHookedMethod(MethodHookParam param) throws Throwable {
    }

    @Override
    protected final void afterHookedMethod(MethodHookParam param) throws Throwable {
    }

    public static XC_MethodReplacement returnConstant(final Object result) {
        return new XC_MethodReplacement();
    }

    public static XC_MethodReplacement doNothing() {
        return new XC_MethodReplacement();
    }
}
