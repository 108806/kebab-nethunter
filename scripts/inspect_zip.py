import zipfile
p=r"C:\KEBAB\downloads\oos12\KB2003_11.C.33_1330_202207310007_EU.zip"
with zipfile.ZipFile(p) as z:
    for i in z.infolist():
        print(f"{i.file_size}\t{i.filename}")
    for n in ['META-INF/com/android/metadata','payload_properties.txt']:
        if n in z.namelist():
            print('---'+n)
            print(z.read(n).decode('utf-8','replace'))
