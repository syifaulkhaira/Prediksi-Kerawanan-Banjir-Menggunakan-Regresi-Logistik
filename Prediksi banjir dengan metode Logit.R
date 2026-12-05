# Validasi model regresi logistik kerawanan banjir
# Data tidak disertakan di repository ini.

library(readxl)
library(car)
library(generalhoslem)
library(caret)
library(pROC)

# Panggil data (pilih file Excel dari komputer)
data <- as.data.frame(read_excel(file.choose()))
str(data)

# Ubah variabel kategori menjadi factor
kolom_kategori <- c("Jenis Tanah", "Tutupan Lahan", "Jarak Dari Sungai")
data[kolom_kategori] <- lapply(data[kolom_kategori], factor)

# Cek kategori dan jumlah datanya (kategori pertama = acuan)
for (kolom in kolom_kategori) {
  cat("\n", kolom, "\n")
  print(table(data[[kolom]], useNA = "ifany"))
}

# Pisah X (fitur) dan y (target)
X <- data[, c("Jenis Tanah", "Curah Hujan", "Tutupan Lahan", "Jarak Dari Sungai",
              "MNDWI", "NDVI", "NDWI", "ketinggian", "kemiringan")]
y <- data$historis_banjir # 0 atau 1

# Split data (70% train, 30% test)
set.seed(189)
trainIndex <- createDataPartition(y, p = 0.7, list = FALSE)
X_train <- X[trainIndex, ]
X_test <- X[-trainIndex, ]
y_train <- y[trainIndex]
y_test <- y[-trainIndex]

# Training model regresi logistik
model <- glm(y_train ~ ., data = cbind(y_train, X_train), family = binomial)
summary(model)
vif(model)

# Koefisien, odds ratio, dan selang kepercayaan 95% untuk odds ratio
koefisien <- coef(model)
odds_ratio <- exp(koefisien)
selang_kepercayaan_OR <- exp(confint(model, level = 0.95))

tabel_OR <- data.frame(
  Koefisien = koefisien,
  Odds_Ratio = odds_ratio,
  Batas_Bawah_95 = selang_kepercayaan_OR[, 1],
  Batas_Atas_95 = selang_kepercayaan_OR[, 2]
)
print(round(tabel_OR, 4))

# Uji kecocokan model (Hosmer-Lemeshow)
logitgof(y_train, fitted(model))

# Prediksi di test set (threshold 0.5)
y_pred <- predict(model, newdata = X_test, type = "response")
y_pred_class <- ifelse(y_pred > 0.5, 1, 0)

# AUC-ROC
roc_obj <- roc(y_test, y_pred)
auc_value <- auc(roc_obj)
cat("AUC-ROC:", round(auc_value, 3), "\n")
plot(roc_obj, main = "ROC Curve", col = "blue")

# Confusion matrix
conf_matrix <- confusionMatrix(factor(y_pred_class, levels = c(0, 1)),
                               factor(y_test, levels = c(0, 1)),
                               positive = "1")
print(conf_matrix)

# Sensitivity, specificity, dan akurasi
cat("Sensitivity (deteksi banjir):", round(conf_matrix$byClass["Sensitivity"], 3), "\n")
cat("Specificity (deteksi tidak banjir):", round(conf_matrix$byClass["Specificity"], 3), "\n")
cat("Akurasi:", round(conf_matrix$overall["Accuracy"], 3), "\n")
cat("Presisi:", round(presisi, 3), "\n")
