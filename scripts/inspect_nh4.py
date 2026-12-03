import zipfile
p=r"C:\KEBAB\downloads\nethunter\kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip"
with zipfile.ZipFile(p) as z:
    data=z.read('META-INF/com/google/android/update-binary').decode('utf-8',errors='replace')
for i,line in enumerate(data.splitlines()):
    if any(k in line for k in ['kernel-nethunter','anykernel','boot-patcher','flash_boot','Boot-Patcher','KERNEL','install_kernel']):
        print(f"{i+1}: {line[:200]}")
