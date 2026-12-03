import zipfile,re
p=r"C:\KEBAB\downloads\nethunter\kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip"
with zipfile.ZipFile(p) as z:
    data=z.read('META-INF/com/google/android/update-binary').decode('utf-8',errors='replace')
# print lines around flash/boot-patcher
lines=data.splitlines()
for i,l in enumerate(lines):
    if 'boot-patcher' in l or 'kernel-nethunter' in l or 'anykernel' in l.lower() or 'install_kernel' in l.lower() or 'do_ak' in l.lower():
        for j in range(max(0,i-2),min(len(lines),i+5)):
            print(f"{j+1}: {lines[j][:220]}")
        print('---')
