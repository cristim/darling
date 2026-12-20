/*
 This file is part of Darling.

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

#include <Accounts/ACAccountType.h>

// GUESS: the values are not in any public documentation. An app only needs distinct non-nil strings here
// (it builds arrays and dictionaries keyed by them), so each is "com.apple.account." plus the type's name.
NSString *const ACAccountTypeIdentifierAppleAccount = @"com.apple.account.AppleAccount";
NSString *const ACAccountTypeIdentifierExchange = @"com.apple.account.Exchange";
NSString *const ACAccountTypeIdentifierGmail = @"com.apple.account.Gmail";
NSString *const ACAccountTypeIdentifierYahoo = @"com.apple.account.Yahoo";
NSString *const ACAccountTypeIdentifierAol = @"com.apple.account.Aol";
NSString *const ACAccountTypeIdentifierHotmail = @"com.apple.account.Hotmail";
NSString *const ACAccountTypeIdentifierIMAP = @"com.apple.account.IMAP";
NSString *const ACAccountTypeIdentifierIMAPNotes = @"com.apple.account.IMAPNotes";

// GUESS, same reasoning.
NSString *const ACAccountDataclassNotes = @"com.apple.Dataclass.Notes";
