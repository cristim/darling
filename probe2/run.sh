ulimit -c 0
cd "$(dirname "$0")" || exit 1
sw_vers -productVersion
F="-framework Foundation -framework CoreGraphics -framework CoreText -framework ImageIO -framework MediaAccessibility"
t() { name=$1; shift; echo "=== $name"; if clang -w -fno-objc-arc "$@" $F -o "$TMPDIR/$name"; then "$TMPDIR/$name"; echo "exit $?"; else echo "compile failed"; fi; }
for n in corepdf_layout mediaaccessibility_caption_metadata coregraphics_display_list; do t apple_$n apple/$n.m; done
for v in old new; do
    t ${v}_corepdf corepdf_ours.m stubs.m ${v}pdf/src/*.m -Istubs -I${v}pdf/include -I${v}pdf/src
    t ${v}_displaylist dl_counts.m ${v}dl/CGDisplayList.m
    t ${v}_xmp xmp.m ${v}xmp/CGImageMetadataXMP.m
done
t none_displaylist dl_counts.m newdl_none.m
echo "=== done"
