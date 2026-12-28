#import <Foundation/Foundation.h>
#import <Capacitor/Capacitor.h>

CAP_PLUGIN(SostoyanieSecurePlugin, "SostoyanieSecure",
    CAP_PLUGIN_METHOD(saveKey, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(loadKey, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(deleteKey, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(hasKey, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(biometricAvailable, CAPPluginReturnPromise);
)
