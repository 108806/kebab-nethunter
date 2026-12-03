import zipfile
p=r"C:\KEBAB\downloads\nethunter\kali-nethunter-2026.3-oneplus8-oos-twelve-full.zip"
with zipfile.ZipFile(p) as z:
    for name in z.namelist():
        if name.endswith('.sh') or name.endswith('update-binary') or name.endswith('env.sh'):
            data=z.read(name).decode('utf-8','replace')
            if 'kernel-nethunter' in data or 'flash_kernel' in data.lower() or 'do.kernel' in data.lower():
                for i,l in enumerate(data.splitlines()):
                    if 'kernel-nethunter' in l or 'flash_kernel' in l.lower() or 'do.kernel' in l.lower() or 'anykernel' in l.lower():
                        print(f"{name}:{i+1}: {l[:200]}")
