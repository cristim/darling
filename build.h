set +e
cat <<'N' | sort > want.txt
_OBJC_CLASS_$_FMPreferencesUtil
_OBJC_CLASS_$_FMFFence
_OBJC_CLASS_$_FMDSharedConfiguration
_OBJC_CLASS_$_BluetoothManager
_OBJC_CLASS_$_BTAudioSession
_OBJC_CLASS_$_BTMItem
_OBJC_CLASS_$_BTMManager
_BRCloudDocsErrorDomain
_OBJC_CLASS_$_CSCloudSharing
_OBJC_CLASS_$_FAProfilePictureStore
_OBJC_CLASS_$_CBDeviceCollectionView
_kMSASModelErrorDomain
N
ALL="FMCoreLite FMF FindMyDevice BluetoothManager BluetoothServices BackgroundTaskManagement CloudDocs CloudSharing FamilyCircleUI CoreBluetoothUI CoreMediaStream"
build() { # arch root
  for f in $ALL; do
    mkdir -p $2/$f.framework
    x=""; [ $f = CoreBluetoothUI ] && x="-framework AppKit"
    xcrun clang -arch $1 -dynamiclib -Werror -I . $f.m -framework Foundation $x -lobjc -o $2/$f.framework/$f || echo "SY $1 FAIL compile $f"
  done
}
for a in x86_64 arm64; do
  build $a root-$a
  : > have.txt
  for f in $ALL; do xcrun nm -gUj root-$a/$f.framework/$f >> have.txt; done
  sort -u have.txt -o have.txt
  echo "SY $a wanted $(wc -l < want.txt | tr -d ' ') missing $(comm -13 have.txt want.txt | wc -l | tr -d ' ') exported $(wc -l < have.txt | tr -d ' ')"
  comm -23 have.txt want.txt | grep -v METACLASS | sed 's/^/SY extra /'
done
a=$(uname -m)
xcrun clang -arch $a -Werror small_private_frameworks.m -framework Foundation -lobjc -o t || echo "SY FAIL compile test"
./t --names-only > apple.log 2>&1; echo "SY $a names against Apple exit $?"; grep -E '^FAIL|failures' apple.log | sed 's/^/SY apple /'
./t $PWD/root-$a > ours.log 2>&1; echo "SY $a test against ours exit $?"; grep -E '^ok|^FAIL|failures' ours.log | sed 's/^/SY ours /'
sed -i '' 's/(CBDeviceCollectionView, NSViewController)/(CBDeviceCollectionView, NSObject)/' CoreBluetoothUI.m
sed -i '' 's/@"MSASModelErrorDomain"/@"wrong"/' CoreMediaStream.m
sed -i '' 's/BTMManager/BTMManagerX/g' BackgroundTaskManagement.m
sed -i '' 's/DARLING_STUB_CLASS_INIT(FMFFence, NSObject)/DARLING_STUB_CLASS(FMFFence)/' FMF.m
build $a root-fault
./t $PWD/root-fault > fault.log 2>&1; echo "SY $a test against planted faults exit $?"; grep -E '^FAIL|failures' fault.log | sed 's/^/SY fault /'
