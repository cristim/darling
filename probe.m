#import <Foundation/Foundation.h>
#import <NetworkExtension/NetworkExtension.h>
#include <stdio.h>

int main(void) {
    @autoreleasepool {
        printf("ID NEVPNErrorDomain=%s\n", [NEVPNErrorDomain UTF8String]);
        printf("ID NEVPNStatusDidChangeNotification=%s\n", [NEVPNStatusDidChangeNotification UTF8String]);
        printf("ID NEVPNConfigurationChangeNotification=%s\n", [NEVPNConfigurationChangeNotification UTF8String]);

        printf("ENUM NEVPNError=%ld,%ld,%ld,%ld,%ld,%ld\n",
               (long)NEVPNErrorConfigurationInvalid,
               (long)NEVPNErrorConfigurationDisabled,
               (long)NEVPNErrorConnectionFailed,
               (long)NEVPNErrorConfigurationStale,
               (long)NEVPNErrorConfigurationReadWriteFailed,
               (long)NEVPNErrorConfigurationUnknown);

        printf("ENUM NEVPNStatus=%ld,%ld,%ld,%ld,%ld,%ld\n",
               (long)NEVPNStatusInvalid,
               (long)NEVPNStatusDisconnected,
               (long)NEVPNStatusConnecting,
               (long)NEVPNStatusConnected,
               (long)NEVPNStatusReasserting,
               (long)NEVPNStatusDisconnecting);

        printf("ENUM NEVPNIKEAuth=%ld,%ld,%ld\n",
               (long)NEVPNIKEAuthenticationMethodNone,
               (long)NEVPNIKEAuthenticationMethodCertificate,
               (long)NEVPNIKEAuthenticationMethodSharedSecret);

        printf("ENUM NEOnDemandRuleAction=%ld,%ld,%ld,%ld\n",
               (long)NEOnDemandRuleActionConnect,
               (long)NEOnDemandRuleActionDisconnect,
               (long)NEOnDemandRuleActionEvaluateConnection,
               (long)NEOnDemandRuleActionIgnore);

        printf("ENUM NEOnDemandRuleInterfaceType=%ld,%ld,%ld\n",
               (long)NEOnDemandRuleInterfaceTypeAny,
               (long)NEOnDemandRuleInterfaceTypeEthernet,
               (long)NEOnDemandRuleInterfaceTypeWiFi);

        printf("ENUM NEVPNIKEv2Enc=%ld,%ld,%ld,%ld,%ld,%ld,%ld\n",
               (long)NEVPNIKEv2EncryptionAlgorithmDES,
               (long)NEVPNIKEv2EncryptionAlgorithm3DES,
               (long)NEVPNIKEv2EncryptionAlgorithmAES128,
               (long)NEVPNIKEv2EncryptionAlgorithmAES256,
               (long)NEVPNIKEv2EncryptionAlgorithmAES128GCM,
               (long)NEVPNIKEv2EncryptionAlgorithmAES256GCM,
               (long)NEVPNIKEv2EncryptionAlgorithmChaCha20Poly1305);

        printf("ENUM NEVPNIKEv2Int=%ld,%ld,%ld,%ld,%ld\n",
               (long)NEVPNIKEv2IntegrityAlgorithmSHA96,
               (long)NEVPNIKEv2IntegrityAlgorithmSHA160,
               (long)NEVPNIKEv2IntegrityAlgorithmSHA256,
               (long)NEVPNIKEv2IntegrityAlgorithmSHA384,
               (long)NEVPNIKEv2IntegrityAlgorithmSHA512);

        printf("ENUM NEVPNIKEv2DH=%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld\n",
               (long)NEVPNIKEv2DiffieHellmanGroupInvalid,
               (long)NEVPNIKEv2DiffieHellmanGroup1,
               (long)NEVPNIKEv2DiffieHellmanGroup2,
               (long)NEVPNIKEv2DiffieHellmanGroup5,
               (long)NEVPNIKEv2DiffieHellmanGroup14,
               (long)NEVPNIKEv2DiffieHellmanGroup15,
               (long)NEVPNIKEv2DiffieHellmanGroup16,
               (long)NEVPNIKEv2DiffieHellmanGroup17,
               (long)NEVPNIKEv2DiffieHellmanGroup18,
               (long)NEVPNIKEv2DiffieHellmanGroup19,
               (long)NEVPNIKEv2DiffieHellmanGroup20,
               (long)NEVPNIKEv2DiffieHellmanGroup21);

        printf("ENUM NEVPNIKEv2Cert=%ld,%ld,%ld,%ld,%ld\n",
               (long)NEVPNIKEv2CertificateTypeRSA,
               (long)NEVPNIKEv2CertificateTypeECDSA256,
               (long)NEVPNIKEv2CertificateTypeECDSA384,
               (long)NEVPNIKEv2CertificateTypeECDSA521,
               (long)NEVPNIKEv2CertificateTypeEd25519);

        printf("ENUM NEVPNIKEv2DPD=%ld,%ld,%ld,%ld\n",
               (long)NEVPNIKEv2DeadPeerDetectionRateNone,
               (long)NEVPNIKEv2DeadPeerDetectionRateLow,
               (long)NEVPNIKEv2DeadPeerDetectionRateMedium,
               (long)NEVPNIKEv2DeadPeerDetectionRateHigh);

        NEVPNProtocolIKEv2 *ike = [[NEVPNProtocolIKEv2 alloc] init];
        printf("DEF ikev2: dpd=%ld cert=%ld pfs=%d mobike=%d nat=%d rev=%d auth=%ld ext=%d disc=%d\n",
               (long)ike.deadPeerDetectionRate,
               (long)ike.certificateType,
               ike.enablePFS ? 1 : 0,
               ike.disableMOBIKE ? 1 : 0,
               ike.disableRedirect ? 1 : 0,
               ike.enableRevocationCheck ? 1 : 0,
               (long)ike.authenticationMethod,
               ike.useExtendedAuthentication ? 1 : 0,
               ike.disconnectOnSleep ? 1 : 0);
        printf("DEF ikeSA: enc=%ld int=%ld dh=%ld life=%ld\n",
               (long)ike.IKESecurityAssociationParameters.encryptionAlgorithm,
               (long)ike.IKESecurityAssociationParameters.integrityAlgorithm,
               (long)ike.IKESecurityAssociationParameters.diffieHellmanGroup,
               (long)ike.IKESecurityAssociationParameters.lifetimeMinutes);
        printf("DEF childSA: enc=%ld int=%ld dh=%ld life=%ld\n",
               (long)ike.childSecurityAssociationParameters.encryptionAlgorithm,
               (long)ike.childSecurityAssociationParameters.integrityAlgorithm,
               (long)ike.childSecurityAssociationParameters.diffieHellmanGroup,
               (long)ike.childSecurityAssociationParameters.lifetimeMinutes);

        NEOnDemandRuleConnect *rc = [[NEOnDemandRuleConnect alloc] init];
        NEOnDemandRuleDisconnect *rd = [[NEOnDemandRuleDisconnect alloc] init];
        NEOnDemandRuleIgnore *ri = [[NEOnDemandRuleIgnore alloc] init];
        NEOnDemandRuleEvaluateConnection *re = [[NEOnDemandRuleEvaluateConnection alloc] init];
        printf("DEF rules: c=%ld d=%ld i=%ld e=%ld iface=%ld\n",
               (long)rc.action, (long)rd.action, (long)ri.action, (long)re.action,
               (long)rc.interfaceTypeMatch);

        NEProxySettings *ps = [[NEProxySettings alloc] init];
        printf("DEF proxy: pac=%d http=%d https=%d exclSimple=%d\n",
               ps.autoProxyConfigurationEnabled ? 1 : 0,
               ps.HTTPEnabled ? 1 : 0,
               ps.HTTPSEnabled ? 1 : 0,
               ps.excludeSimpleHostnames ? 1 : 0);

        NEVPNManager *mgr = [NEVPNManager sharedManager];
        printf("DEF mgr: enabled=%d onDemand=%d status=%ld connNil=%d\n",
               mgr.isEnabled ? 1 : 0,
               mgr.isOnDemandEnabled ? 1 : 0,
               (long)mgr.connection.status,
               mgr.connection == nil ? 1 : 0);
        printf("DONE\n");
    }
    return 0;
}
