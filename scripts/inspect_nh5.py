import zipfile,re
p=r"C:\KEBAB\downloads\nethunter\kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip"
with zipfile.ZipFile(p) as z:
    data=z.read('META-INF/com/google/android/update-binary').decode('utf-8',errors='replace')
for i,line in enumerate(data.splitlines()):
    if re.search(r'kernel|boot-patcher|anykernel|flash|ak3|image|boot\.img',line,re.I):
        print(f"{i+1}: {line[:220]}")
