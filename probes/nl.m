#import <Foundation/Foundation.h>
#import <NaturalLanguage/NaturalLanguage.h>
int main(void)
{
#define P(name) printf("%s %s\n", #name, [NLLanguage##name UTF8String])
    P(Amharic); P(Arabic); P(Armenian); P(Bengali); P(Bulgarian); P(Burmese); P(Catalan); P(Cherokee);
    P(Croatian); P(Czech); P(Danish); P(Dutch); P(English); P(Finnish); P(French); P(Georgian); P(German);
    P(Greek); P(Gujarati); P(Hebrew); P(Hindi); P(Hungarian); P(Icelandic); P(Indonesian); P(Italian);
    P(Japanese); P(Kannada); P(Kazakh); P(Khmer); P(Korean); P(Lao); P(Malay); P(Malayalam); P(Marathi);
    P(Mongolian); P(Norwegian); P(Oriya); P(Persian); P(Polish); P(Portuguese); P(Punjabi); P(Romanian);
    P(Russian); P(SimplifiedChinese); P(Sinhalese); P(Slovak); P(Spanish); P(Swedish); P(Tamil); P(Telugu);
    P(Thai); P(Tibetan); P(TraditionalChinese); P(Turkish); P(Ukrainian); P(Urdu); P(Vietnamese);
    P(Undetermined);
    return 0;
}
