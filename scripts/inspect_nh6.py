import zipfile
p=r"C:\KEBAB\downloads\nethunter\kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip"
with zipfile.ZipFile(p) as z:
    for n in ['tools/install.sh','tools/do_install.sh','META-INF/com/google/android/updater-script']:
        if n in z.namelist():
            print('====',n)
            print(z.read(n).decode('utf-8','replace')[:3000])
