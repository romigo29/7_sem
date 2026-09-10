import numpy as np
import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt
from build_histogram import *
from sklearn.impute import KNNImputer
from sklearn.preprocessing import LabelEncoder, Normalizer

pd.set_option('display.max_columns', None)

df = pd.read_csv("social_media_vs_productivity.csv")
# Исходный датасет
print("Исходный датасет")
df.info()

#расчетный вывод пропусков
print("Расчетный вывод пропусков")
print(df.isna().sum())

#визуализация пропусков
plt.figure(figsize=(12, 6))
sns.heatmap(df.isna(), yticklabels=False)

plt.title("Визуализация пропущенных значений")
plt.xlabel("Столбцы")
plt.ylabel("Строки")
plt.show()

#удаление пропусков
missing_per_row = df.isna().sum(axis=1)
original_len = len(df)
print("Количество строк до удаления: ", original_len)
df_modified  = df[missing_per_row < 3]
modified_len = len(df_modified)
print("Количество строк после удаления: ", modified_len)
print("Количество удаленных строк: ", original_len - modified_len)

print("Оставшиеся пропуски: ")
print(df_modified.isna().sum())

#замена оставшихся пропусков
df_modified["daily_social_media_time"] = df_modified["daily_social_media_time"].fillna(
    df_modified["daily_social_media_time"].mean()
)

df_modified["stress_level"] = df_modified["stress_level"].fillna(
    df_modified["stress_level"].median()
)

df_modified["perceived_productivity_score"] = (
    df_modified["perceived_productivity_score"]
    .fillna(df_modified["perceived_productivity_score"].median())
)

df_modified["actual_productivity_score"] = (
    df_modified["actual_productivity_score"]
    .fillna(df_modified["actual_productivity_score"].median())
)

df_modified["job_satisfaction_score"] = (
    df_modified["job_satisfaction_score"]
    .fillna(df_modified["job_satisfaction_score"].median())
)

columns_for_knn = [
    "daily_social_media_time",
    "screen_time_before_sleep",
    "stress_level",
    "sleep_hours",
    "work_hours_per_day"
]

imputer = KNNImputer(n_neighbors=5)
df_modified[columns_for_knn] = imputer.fit_transform(df_modified[columns_for_knn])


#визуализация до и после пропусков
build_histogram(df, df_modified)


#проверка на дубликаты (их нет)
duplicates = df_modified.duplicated().sum()
print("Количество дубликатов: ", duplicates)


#визуальная проверка выбросов
plt.figure(figsize=(10, 5))

plt.boxplot(
    df_modified["daily_social_media_time"].dropna(),
    orientation='horizontal'
)

plt.title("Выбросы в daily_social_media_time")
plt.xlabel("Daily social media time")

plt.show()



#проверка на наличие выбросов

numeric_columns = df_modified.select_dtypes(include="number").columns

print("Числовые столбцы:")
print(numeric_columns)

outliers = {}

for column in numeric_columns:
    Q1 = df_modified[column].quantile(0.25)
    Q3 = df_modified[column].quantile(0.75)

    IQR = Q3 - Q1

    lower_bound = Q1 - 1.5 * IQR
    upper_bound = Q3 + 1.5 * IQR

    column_outliers = df_modified[
        (df_modified[column] < lower_bound) |
        (df_modified[column] > upper_bound)
    ]

    outliers[column] = column_outliers

    print(f"{column}: {len(column_outliers)} выбросов")

    #удаление выбросов
    if len(column_outliers) > 0:
        df_modified = df_modified[
            (df_modified[column] >= lower_bound) &
            (df_modified[column] <= upper_bound)
        ].copy()

        print(f"Удалено строк из-за выбросов в {column}: {len(column_outliers)}")


#методы кодирования
#label encoding
categorical_columns = df_modified.select_dtypes(include=["object", "string"]).columns

df_label = df_modified.copy()

for column in categorical_columns:
    encoder = LabelEncoder()

    df_label[column] = encoder.fit_transform(df_label[column].astype(str))


bool_columns = df_label.select_dtypes(include="bool").columns
df_label[bool_columns] = df_label[bool_columns].astype(int)

print("Данные после Label Encoding:")
print(df_label.head())


#one hot encoding
df_onehot = pd.get_dummies(
    df_modified,
    columns=categorical_columns,
    dtype=int
)

bool_columns = df_onehot.select_dtypes(
    include="bool"
).columns

df_onehot[bool_columns] = df_onehot[bool_columns].astype(int)

print("One-hot encoding")
print(df_onehot.columns)



#нормализация
normalizer = Normalizer()

print("Количество NaN:", df_onehot.isna().sum().sum())
missing = df_onehot.isna().sum()


df_normalized = pd.DataFrame(
    normalizer.fit_transform(df_onehot),
    columns=df_onehot.columns,
    index=df_onehot.index
)

print("\nДанные после нормализации:")
print(df_normalized.head())


#сохранение обработанного датасета
df_normalized.to_csv(
    "social_media_vs_productivity_processed.csv",
    index=False
)






