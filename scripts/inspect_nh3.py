import zipfile
p=r"C:\KEBAB\downloads\nethunter\kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip"
with zipfile.ZipFile(p) as z:
    for n in ['META-INF/com/google/android/update-binary','boot-patcher/META-INF/com/google/android/update-binary']:
        if n in z.namelist():
            print('====',n)
            data=z.read(n).decode('utf-8',errors='replace')
            for line in data.splitlines():
                if any(k in line.lower() for k in ['kernel','boot','anykernel','flash','magiskboot','dd if','busybox','chroot','module']):
                    print(line[:220])
