import zipfile
p=r"C:\KEBAB\downloads\nethunter\kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip"
with zipfile.ZipFile(p) as z:
    for n in ['customize.sh','env.sh','boot-patcher/anykernel.sh']:
        if n in z.namelist():
            print('====',n)
            print(z.read(n).decode('utf-8',errors='replace')[:4000])
