// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-class.h>

// Stubs: the methods of these classes are not known.
DARLING_STUB_CLASS(PKCurrencyAmount)
DARLING_STUB_CLASS(PKPaymentService)
DARLING_STUB_CLASS(PKPaymentSetupConfiguration)
DARLING_STUB_CLASS(PKWalletVisibility)

// The results of macOS 26.7.3 for every type from -1 to 399.
NSString *PKLegacyTransitNetworkIdentifierForCredentialType(NSInteger type)
{
	switch (type) {
		case 1: return @"com.apple.transit.emv.americanexpress";
		case 2: return @"com.apple.transit.emv.discover";
		case 3: return @"com.apple.transit.emv.mastercard";
		case 4: return @"com.apple.transit.emv.visa";
		case 6: return @"com.apple.transit.emv.jcb";
		case 9: return @"com.apple.transit.emv.cartesbancaires";
		case 10: return @"com.apple.transit.emv.dankort";
		case 11: return @"com.apple.transit.emv.chinaunionpay";
		case 12: return @"com.apple.transit.emv.eftpos";
		case 13: return @"com.apple.transit.emv.interac";
		case 14: return @"com.apple.transit.emv.mada";
		case 15: return @"com.apple.transit.emv.maestro";
		case 16: return @"com.apple.transit.emv.electron";
		case 17: return @"com.apple.transit.emv.vpay";
		case 18: return @"com.apple.transit.emv.girocard";
		case 19: return @"com.apple.transit.emv.mir";
		case 20: return @"com.apple.transit.emv.bancomat";
		case 21: return @"com.apple.transit.emv.bancontact";
		case 22: return @"com.apple.transit.emv.postfinanceag";
		case 23: return @"com.apple.transit.emv.elcorteingles";
		case 24: return @"com.apple.transit.emv.bankaxept";
		case 25: return @"com.apple.transit.emv.meeza";
		case 26: return @"com.apple.transit.emv.napas";
		case 28: return @"com.apple.transit.emv.himyan";
		case 29: return @"com.apple.transit.emv.jaywan";
		case 30: return @"com.apple.transit.emv.mydebit";
		case 103: return @"transit.felica.suica";
		case 108: return @"transit.apple.bmac";
		case 109: return @"transit.apple.sptcc";
		default: return nil;
	}
}
