import zipfile, os
p=r"C:\KEBAB\downloads\nethunter\kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip"
with zipfile.ZipFile(p) as z:
    names=z.namelist()
    for n in names[:60]:
        print(n)
    print('---')
    for pat in ['module.prop','anykernel','META-INF/com/google/android/update-binary','install','busybox','magisk']:
        hits=[n for n in names if pat.lower() in n.lower()]
        print(pat, len(hits))
        for h in hits[:10]: print(' ',h)
