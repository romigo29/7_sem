import numpy as np
import pandas as pd


from sklearn.preprocessing import StandardScaler
from sklearn.impute import KNNImputer

FILE_PATH = "social_media_vs_productivity.csv"
TARGET = "actual_productivity_score"

def preprocess_data():
    df = pd.read_csv(FILE_PATH)

    print("\nПервые пять строк:")
    print(df.head())

    print("\nКоличество пропусков:")
    print(df.isna().sum().sort_values(ascending=False))
    print("\nКоличество полных дубликатов:")
    print(df.duplicated().sum())

    df_processed = df.copy()

    df_processed = df_processed.dropna(subset=[TARGET])

    # Выбираем числовые столбцы
    numeric_columns = df_processed.select_dtypes(
        include=[np.number]
    ).columns.tolist()

    # Заполняем пропуски в числовых признаках медианами
    # Целевую переменную исключаем
    numeric_features = [
        column for column in numeric_columns
        if column != TARGET
    ]

    scaler = StandardScaler()
    scaled_numeric_data = scaler.fit_transform(df_processed[numeric_features])

    knn_imputer = KNNImputer(n_neighbors=5, weights="distance")

    imputed_scaled_data = knn_imputer.fit_transform(scaled_numeric_data)
    imputed_numeric_data = scaler.inverse_transform(imputed_scaled_data)
    df_processed[numeric_features] = imputed_numeric_data

    # Заполняем пропуски в категориальных столбцах модой
    categorical_columns = df_processed.select_dtypes(
        include=["object", "string"]
    ).columns.tolist()

    for column in categorical_columns:
        if df_processed[column].isna().any():
            df_processed[column] = df_processed[column].fillna(
                df_processed[column].mode()[0]
            )

    print("\nПропуски после обработки:")
    print(df_processed.isna().sum().sort_values(ascending=False))

    # One-Hot кодирование признаков
    categorical_columns = (
        df_processed
        .select_dtypes(include=["object", "string"])
        .columns
        .tolist()
    )

    df_processed = pd.get_dummies(
        df_processed,
        columns=categorical_columns,
        dtype=int
    )

    # Label кодирование булевых значений
    boolean_columns = [
        "uses_focus_apps",
        "has_digital_wellbeing_enabled"
    ]

    for column in boolean_columns:
        df_processed[column] = df_processed[column].astype(int)

    # Сохраняем подготовленный набор
    df_processed.to_csv(
        "social_media_vs_productivity_processed.csv",
        index=False
    )

    print(df_processed.head())