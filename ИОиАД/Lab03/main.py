import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.linear_model import LinearRegression

from sklearn.metrics import (
    r2_score,
    mean_absolute_error,
    mean_squared_error
)
from sklearn.model_selection import train_test_split

from preprocess_data import *


pd.set_option('display.max_columns', None)

TARGET = "actual_productivity_score"

# ПРЕДОБРАБОТКА ДАННЫХ
#preprocess_data()

df_processed = pd.read_csv("social_media_vs_productivity_processed.csv")


#тепловая карта матрицы корреляций
numeric_df = df_processed.select_dtypes(include=["number"])
correlation_matrix = numeric_df.corr()

plt.figure(figsize=(15, 11))

sns.heatmap(
    correlation_matrix,
    annot=True,
    fmt=".2f",
    cmap="coolwarm",
    center=0,
    linewidths=0.5
)

plt.title("Матрица корреляций числовых признаков")
plt.xticks(rotation=45, ha="right")
plt.yticks(rotation=0)
plt.tight_layout()
plt.show()

target_correlations = (
    correlation_matrix[TARGET]
    .drop(TARGET)
    .sort_values(key=abs, ascending=False)
)

print("\nКорреляция признаков с actual_productivity_score:")
print(target_correlations)

#матрица диаграммы рассеивания
pairplot_columns = [
    TARGET,
    "perceived_productivity_score",
    "job_satisfaction_score",
    "daily_social_media_time",
    "stress_level",
    "sleep_hours",
    "number_of_notifications",
    "days_feeling_burnout_per_month",
    "coffee_consumption_per_day"
]

pairplot_sample = df_processed[pairplot_columns].sample(
    n=min(2000, len(df_processed)),
    random_state=42
)

pairgrid = sns.pairplot(
    pairplot_sample,
    corner=True,
    diag_kind="hist",
    height=2.2,
    aspect=1,
    plot_kws={
        "alpha": 0.35,
        "s": 18
    },
    diag_kws={
        "bins": 20,
        "edgecolor": "black"
    }
)

for ax in pairgrid.axes.flat:
    if ax is not None:
        ax.yaxis.label.set_rotation(0)
        ax.yaxis.label.set_horizontalalignment("right")
        ax.yaxis.label.set_verticalalignment("center")
        ax.yaxis.labelpad = 60

        ax.xaxis.label.set_rotation(45)
        ax.xaxis.label.set_horizontalalignment("right")
        ax.xaxis.labelpad = 10

plt.suptitle(
    "Матрица диаграмм рассеяния",
    y=1.02
)

plt.subplots_adjust(
    left=0.24,
    bottom=0.27
)
plt.show()


#простая линейная регрессия
simple_feature = "perceived_productivity_score"

X_simple = df_processed[[simple_feature]]
y = df_processed[TARGET]

X_simple_train, X_simple_test, y_train, y_test = train_test_split(X_simple, y, test_size=0.2, random_state=42)

simple_model = LinearRegression()
simple_model.fit(X_simple_train, y_train)

simple_predictions = simple_model.predict(X_simple_test)

simple_r2 = float(r2_score(y_test, simple_predictions))
simple_mae = float(mean_absolute_error(y_test, simple_predictions))
simple_rmse = float(np.sqrt(mean_squared_error(y_test, simple_predictions)))

coefficient = float(simple_model.coef_[0])
intercept = float(simple_model.intercept_)

print("Используемый признак:", simple_feature)
print("Коэффициент модели:", coefficient)
print("Свободный член:", intercept)

print("R²:", round(simple_r2, 4))
print("MAE:", round(simple_mae, 4))
print("RMSE:", round(simple_rmse, 4))


plot_data = X_simple_test.copy()
plot_data["actual"] = y_test
plot_data["predicted"] = simple_predictions

plt.scatter(
    plot_data[simple_feature],
    plot_data["actual"],
    alpha=0.25,
    s=20,
    label="Фактические значения"
)

plt.plot(
    plot_data[simple_feature],
    plot_data["predicted"],
    color="red",
    linewidth=2.5,
    label="Линия регрессии"
)

plt.xlabel("Оценка воспринимаемой продуктивности")
plt.ylabel("Фактическая продуктивность")
plt.title(
    "Простая линейная регрессия\n"
    f"R² = {simple_r2:.4f}"
)
plt.grid(alpha=0.25)
plt.legend()
plt.tight_layout()
plt.show()



#множественная линейная регрессия
multiple_features = [
    "perceived_productivity_score",
    "job_satisfaction_score",
]

X_multiple = df_processed[multiple_features]

X_multiple_train, X_multiple_test, y_train_multiple, y_test_multiple = (
    train_test_split(
        X_multiple,
        y,
        test_size=0.2,
        random_state=42
    )
)

multiple_model = LinearRegression()

multiple_model.fit(X_multiple_train, y_train_multiple)

multiple_predictions = multiple_model.predict(X_multiple_test)

multiple_r2 = r2_score(y_test_multiple,multiple_predictions)
multiple_mae = mean_absolute_error(y_test_multiple,multiple_predictions)
multiple_rmse = np.sqrt(mean_squared_error(y_test_multiple,multiple_predictions))

print("\nМножественная регрессия")
print("R²:", round(multiple_r2, 4))
print("MAE:", round(multiple_mae, 4))
print("RMSE:", round(multiple_rmse, 4))

coefficients = pd.DataFrame({
    "Признак": multiple_features,
    "Коэффициент": multiple_model.coef_
})

coefficients["Абсолютный коэффициент"] = (
    coefficients["Коэффициент"].abs()
)

coefficients = coefficients.sort_values(
    by="Абсолютный коэффициент",
    ascending=False
)

print("\nКоэффициенты множественной модели:")
print(
    coefficients[
        ["Признак", "Коэффициент"]
    ].to_string(index=False)
)

print(
    "\nСвободный член:",
    multiple_model.intercept_
)

plt.figure(figsize=(8, 7))

plt.scatter(
    y_test_multiple,
    multiple_predictions,
    alpha=0.3,
    s=20
)

minimum = min(
    y_test_multiple.min(),
    multiple_predictions.min()
)

maximum = max(
    y_test_multiple.max(),
    multiple_predictions.max()
)

plt.plot(
    [minimum, maximum],
    [minimum, maximum],
    color="red",
    linewidth=2,
    linestyle="--",
    label="Идеальное предсказание"
)

plt.xlabel("Фактическая продуктивность")
plt.ylabel("Предсказанная продуктивность")
plt.title(
    "Результаты множественной регрессии\n"
    f"R² = {multiple_r2:.4f}"
)
plt.grid(alpha=0.25)
plt.legend()
plt.tight_layout()
plt.show()






