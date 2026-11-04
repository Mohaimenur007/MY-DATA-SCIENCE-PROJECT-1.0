library(dplyr)
library(factoextra)

set.seed(123) 

maternal <- read.csv(
  "maternal_moderate_burden_5210.csv",
  na.strings = c("", "NA")
)

maternal_original <- maternal   

View(maternal)
dim(maternal)
str(maternal)
head(maternal)
summary(maternal)

colSums(is.na(maternal))

num_cols_miss <- c("age_years", "bmi_pre_pregnancy",
                   "hemoglobin_gdl", "fasting_glucose_mgdl")
for (col in num_cols_miss) {
  idx <- sample(1:nrow(maternal), 150)
  maternal[idx, col] <- NA
}

cat_cols_miss <- c("anemia_status", "delivery_mode", "primary_complication")
for (col in cat_cols_miss) {
  idx <- sample(1:nrow(maternal), 100)
  maternal[idx, col] <- NA
}

colSums(is.na(maternal))

round(
  colSums(is.na(maternal)) /
    nrow(maternal) * 100,
  2
)

maternal_discard <- na.omit(maternal)
nrow(maternal)            
nrow(maternal_discard)    

get_mode <- function(x) {
  x  <- x[!is.na(x)]
  ux <- unique(x)
  ux[which.max(tabulate(match(x, ux)))]
}

maternal_impute <- maternal

num_cols <- names(maternal_impute)[sapply(maternal_impute, is.numeric)]
for (col in num_cols) {
  avg <- mean(maternal_impute[[col]], na.rm = TRUE)
  if (all(maternal_impute[[col]][!is.na(maternal_impute[[col]])] %% 1 == 0)) {
    avg <- round(avg)
  }
  maternal_impute[[col]][is.na(maternal_impute[[col]])] <- avg
}

cat_cols <- c("anemia_status", "delivery_mode", "primary_complication",
              "pregnancy_outcome", "risk_level")
for (col in cat_cols) {
  maternal_impute[[col]][is.na(maternal_impute[[col]])] <- get_mode(maternal_impute[[col]])
}

colSums(is.na(maternal_impute))

maternal <- maternal_impute

noise_idx <- sample(1:nrow(maternal), 20)
maternal$age_years[noise_idx[1:10]]       <- c(150, 200, -5, 0, 99, 180, -10, 120, 250, 3)
maternal$hemoglobin_gdl[noise_idx[11:20]] <- c(-2, 45, 60, 0, 80, -7, 55, 100, 70, 90)

cat_noise_idx <- sample(1:nrow(maternal), 20)
maternal$anemia_status[cat_noise_idx[1:10]] <-
  c("MILD", "Severe", "None", "Moderate ", " mild", "xyz", "unknown", "NONE", "Mildd", "??")
maternal$delivery_mode[cat_noise_idx[11:20]] <-
  c("Vaginal", "VAGINAL", "Caesarean", "CAESAREAN", " vaginal", "abc", "123", "xyz", "Vaginal ", "??")

summary(maternal$age_years)
summary(maternal$hemoglobin_gdl)

boxplot(maternal$age_years, main = "Age with Noise")
boxplot(maternal$hemoglobin_gdl, main = "Hemoglobin with Noise")

sum(maternal$age_years < 13 | maternal$age_years > 55)       
sum(maternal$hemoglobin_gdl < 3 | maternal$hemoglobin_gdl > 20) 

unique(maternal$anemia_status)
table(maternal$anemia_status)
unique(maternal$delivery_mode)
table(maternal$delivery_mode)

maternal$age_years[maternal$age_years < 13 | maternal$age_years > 55] <- NA
maternal$age_years[is.na(maternal$age_years)] <- round(
  mean(maternal$age_years, na.rm = TRUE)
)

maternal$hemoglobin_gdl[maternal$hemoglobin_gdl < 3 | maternal$hemoglobin_gdl > 20] <- NA
maternal$hemoglobin_gdl[is.na(maternal$hemoglobin_gdl)] <- round(
  mean(maternal$hemoglobin_gdl, na.rm = TRUE), 1
)

maternal$anemia_status <- tolower(trimws(maternal$anemia_status))
valid_anemia <- c("none", "mild", "moderate", "severe")
maternal$anemia_status[!(maternal$anemia_status %in% valid_anemia)] <-
  get_mode(maternal$anemia_status)

maternal$delivery_mode <- tolower(trimws(maternal$delivery_mode))
valid_delivery <- c("vaginal", "caesarean")
maternal$delivery_mode[!(maternal$delivery_mode %in% valid_delivery)] <-
  get_mode(maternal$delivery_mode)

summary(maternal$age_years)
summary(maternal$hemoglobin_gdl)
unique(maternal$anemia_status)
unique(maternal$delivery_mode)


class(maternal$gestational_age_weeks)

invalid_ga <- !grepl("^[0-9.]+$", maternal$gestational_age_weeks) &
  !is.na(maternal$gestational_age_weeks)
maternal$gestational_age_weeks[invalid_ga]     
which(invalid_ga)                               

maternal$gestational_age_weeks <- suppressWarnings(
  as.numeric(maternal$gestational_age_weeks)
)
sum(is.na(maternal$gestational_age_weeks))
maternal$gestational_age_weeks[is.na(maternal$gestational_age_weeks)] <- round(
  mean(maternal$gestational_age_weeks, na.rm = TRUE), 1
)
class(maternal$gestational_age_weeks)

inv_idx <- sample(1:nrow(maternal), 5)
maternal$parity[inv_idx] <- maternal$gravidity[inv_idx] + 3   

invalid_parity <- maternal$parity > maternal$gravidity
sum(invalid_parity)
maternal[invalid_parity, c("id", "gravidity", "parity")]
maternal <- maternal[!invalid_parity, ]                      

sum(maternal$diastolic_bp_mmhg >= maternal$systolic_bp_mmhg)

sapply(maternal[sapply(maternal, is.numeric)], function(x) sum(x < 0))

table(maternal$hiv_status)     
table(maternal$proteinuria)    


sum(duplicated(maternal))
maternal <- distinct(maternal)

nrow(maternal)
colSums(is.na(maternal))       


maternal$anemia_status <- factor(maternal$anemia_status,
                                 levels = c("none", "mild", "moderate", "severe"))
maternal$risk_level <- factor(maternal$risk_level,
                              levels = c("low", "moderate", "high"))
maternal$delivery_mode        <- as.factor(maternal$delivery_mode)
maternal$primary_complication <- as.factor(maternal$primary_complication)
maternal$pregnancy_outcome    <- as.factor(maternal$pregnancy_outcome)

maternal$anemia_code       <- as.numeric(maternal$anemia_status)
maternal$risk_level_code   <- as.numeric(maternal$risk_level)
maternal$delivery_code     <- as.numeric(maternal$delivery_mode)
maternal$complication_code <- as.numeric(maternal$primary_complication)
maternal$outcome_code      <- as.numeric(maternal$pregnancy_outcome)

str(maternal)

maternal$mean_arterial_pressure <- round(
  (maternal$systolic_bp_mmhg + 2 * maternal$diastolic_bp_mmhg) / 3, 1
)
maternal$is_adolescent <- ifelse(maternal$age_years < 20, 1, 0)
head(maternal[, c("systolic_bp_mmhg", "diastolic_bp_mmhg",
                  "mean_arterial_pressure", "age_years", "is_adolescent")])

maternal$log_fasting_glucose <- log(maternal$fasting_glucose_mgdl)

par(mfrow = c(1, 2))
hist(maternal$fasting_glucose_mgdl, main = "Fasting Glucose (Original)",
     xlab = "mg/dL", col = "lightblue")
hist(maternal$log_fasting_glucose, main = "Fasting Glucose (Log)",
     xlab = "log(mg/dL)", col = "darkgreen")
par(mfrow = c(1, 1))

cont_cols <- c("age_years", "gravidity", "parity", "gestational_age_weeks",
               "bmi_pre_pregnancy", "systolic_bp_mmhg", "diastolic_bp_mmhg",
               "hemoglobin_gdl", "fasting_glucose_mgdl", "anc_visits")


min_max <- function(x) {
  (x - min(x)) / (max(x) - min(x))
}
maternal_norm <- maternal
maternal_norm[cont_cols] <- lapply(maternal[cont_cols], min_max)
summary(maternal_norm[cont_cols])

maternal_std <- maternal
maternal_std[cont_cols] <- as.data.frame(scale(maternal[cont_cols]))
round(colMeans(maternal_std[cont_cols]), 3)
round(sapply(maternal_std[cont_cols], sd), 3)


boxplot(maternal_std[cont_cols], las = 2, cex.axis = 0.7,
        main = "Boxplot of Continuous Features (Standardized)")


Q1 <- quantile(maternal$systolic_bp_mmhg, 0.25)
Q3 <- quantile(maternal$systolic_bp_mmhg, 0.75)
IQR_value <- IQR(maternal$systolic_bp_mmhg)

lower <- Q1 - 1.5 * IQR_value
upper <- Q3 + 1.5 * IQR_value
lower
upper

outliers <- maternal$systolic_bp_mmhg[
  maternal$systolic_bp_mmhg < lower | maternal$systolic_bp_mmhg > upper
]
length(outliers)
head(sort(outliers, decreasing = TRUE), 20)

boxplot(maternal$systolic_bp_mmhg, main = "Systolic BP Distribution")


count_outliers <- function(x) {
  Q1 <- quantile(x, 0.25)
  Q3 <- quantile(x, 0.75)
  IQR_value <- IQR(x)
  sum(x < Q1 - 1.5 * IQR_value | x > Q3 + 1.5 * IQR_value)
}
sapply(maternal[cont_cols], count_outliers)


maternal_no_outlier <- maternal %>%
  filter(systolic_bp_mmhg >= lower & systolic_bp_mmhg <= upper)
nrow(maternal)
nrow(maternal_no_outlier)

par(mfrow = c(1, 2))
boxplot(maternal$systolic_bp_mmhg, main = "Before Removing")
boxplot(maternal_no_outlier$systolic_bp_mmhg, main = "After Removing")
par(mfrow = c(1, 1))

desc_stats <- data.frame(
  Mean     = sapply(maternal[cont_cols], mean),
  Median   = sapply(maternal[cont_cols], median),
  Mode     = sapply(maternal[cont_cols], get_mode),
  SD       = sapply(maternal[cont_cols], sd),
  Variance = sapply(maternal[cont_cols], var),
  Min      = sapply(maternal[cont_cols], min),
  Max      = sapply(maternal[cont_cols], max),
  Range    = sapply(maternal[cont_cols], function(x) max(x) - min(x)),
  IQR      = sapply(maternal[cont_cols], IQR)
)
round(desc_stats, 2)

quantile(maternal$hemoglobin_gdl)


table(maternal$risk_level)
round(prop.table(table(maternal$risk_level)) * 100, 2)
table(maternal$anemia_status)
table(maternal$primary_complication)


maternal %>%
  group_by(risk_level) %>%
  summarise(
    mean_age        = mean(age_years),
    mean_hemoglobin = mean(hemoglobin_gdl),
    mean_systolic   = mean(systolic_bp_mmhg),
    mean_glucose    = mean(fasting_glucose_mgdl),
    count           = n()
  )


hist(maternal$age_years, main = "Histogram of Age",
     xlab = "Age (years)", col = "skyblue", breaks = 20)

plot(density(maternal$hemoglobin_gdl), main = "Density of Hemoglobin",
     xlab = "Hemoglobin (g/dL)", col = "red", lwd = 2)

barplot(table(maternal$risk_level), main = "Risk Level Count",
        xlab = "Risk Level", ylab = "Frequency",
        col = c("green", "orange", "darkred"))

anemia_tab <- table(maternal$anemia_status)
pie(anemia_tab,
    labels = paste0(names(anemia_tab), " (",
                    round(prop.table(anemia_tab) * 100, 1), "%)"),
    main = "Anemia Status")

boxplot(systolic_bp_mmhg ~ risk_level, data = maternal,
        main = "Systolic BP by Risk Level", xlab = "Risk Level",
        ylab = "Systolic BP (mmHg)", col = c("green", "orange", "red"))

plot(maternal$systolic_bp_mmhg, maternal$diastolic_bp_mmhg,
     col = c("blue", "orange", "red")[maternal$risk_level], pch = 20,
     main = "Systolic vs Diastolic BP",
     xlab = "Systolic BP", ylab = "Diastolic BP")
legend("topleft", legend = levels(maternal$risk_level),
       col = c("blue", "orange", "red"), pch = 20)

cor_matrix <- cor(maternal[cont_cols])
round(cor_matrix, 2)
heatmap(cor_matrix, main = "Correlation Heatmap", symm = TRUE)


set.seed(123)
train_index <- sample(1:nrow(maternal), size = 0.8 * nrow(maternal))

train_data <- maternal[train_index, ]
test_data  <- maternal[-train_index, ]

nrow(maternal)
nrow(train_data)
nrow(test_data)


round(prop.table(table(train_data$risk_level)) * 100, 2)
round(prop.table(table(test_data$risk_level)) * 100, 2)


num_features <- c(cont_cols, "proteinuria", "hiv_status")
cor_with_target <- sapply(train_data[num_features],
                          function(x) cor(x, train_data$risk_level_code))
round(sort(cor_with_target, decreasing = TRUE), 3)

selected_num <- names(cor_with_target[abs(cor_with_target) >= 0.1])
selected_num

cat_features <- c("anemia_status", "delivery_mode",
                  "primary_complication", "pregnancy_outcome")
chi_p <- sapply(cat_features, function(col) {
  suppressWarnings(chisq.test(table(train_data[[col]], train_data$risk_level))$p.value)
})
chi_p

selected_cat <- names(chi_p[chi_p < 0.05])
selected_cat


selected_features <- c(selected_num, selected_cat, "risk_level")

train_selected <- train_data %>% select(all_of(selected_features))
test_selected  <- test_data  %>% select(all_of(selected_features))

head(train_selected)
dim(train_selected)
dim(test_selected)

pca_result <- prcomp(train_data[num_features], scale. = TRUE)
summary(pca_result)

fviz_eig(pca_result)                       
fviz_pca_var(pca_result, repel = TRUE)     
fviz_pca_ind(pca_result, geom = "point",
             habillage = train_data$risk_level)


write.csv(maternal, "maternal_updated_dataset.csv", row.names = FALSE)
write.csv(train_selected, "maternal_train.csv", row.names = FALSE)
write.csv(test_selected,  "maternal_test.csv",  row.names = FALSE)