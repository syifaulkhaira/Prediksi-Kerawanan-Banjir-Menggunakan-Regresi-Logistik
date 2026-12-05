# Prediksi Kerawanan Banjir Menggunakan Regresi Logistik

Penerapan regresi logistik biner untuk memprediksi daerah rawan banjir menggunakan R.

## Variabel
- **Respon:** historis banjir (0 = tidak, 1 = banjir)
- **Prediktor kategori:** Jenis Tanah, Tutupan Lahan dan Jarak dari Sungai
- **Prediktor numerik:** Curah Hujan, MNDWI, NDVI, NDWI, Ketinggian, Kemiringan

## Tahapan Analisis
1. Mengubah variabel kategori menjadi factor
2. Membagi data: 70% latih dan 30% uji
3. Membangun model regresi logistik
4. Memeriksa multikolinearitas (VIF)
5. Menghitung odds ratio dan selang kepercayaan 95%
6. Uji kecocokan model (Hosmer-Lemeshow)
7. Evaluasi: AUC-ROC, sensitivitas, spesifisitas, akurasi, presisi

## Package
readxl, car, generalhoslem, caret, pROC

## Catatan
Data tidak disertakan di repository ini.
