# %% [markdown]
# ## Импорты, настройки и вспомогательные функции

# %%
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from scipy.cluster.hierarchy import linkage, dendrogram, fcluster
from sklearn.cluster import KMeans
from sklearn.preprocessing import MinMaxScaler
from sklearn.metrics import silhouette_samples, davies_bouldin_score
from sklearn import config_context
from threadpoolctl import threadpool_limits

RANDOM_STATE = 42
MAX_CLUSTERING_ROWS = 5_000
K_MAX = 10

plt.rcParams.update({"figure.dpi": 110, "font.size": 10, "axes.titlesize": 12})
pd.set_option("display.max_columns", 30)
pd.set_option("display.width", 160)


def plot_clusters(ax, labels, title, selected_position=None):
    for cluster in np.unique(labels):
        mask = labels == cluster
        ax.scatter(X.loc[mask, "BMI"], X.loc[mask, "PhysHlth"], s=12, alpha=0.45, label=f"Кластер {cluster}")
    if selected_position is not None:
        obj = X.iloc[selected_position]
        ax.scatter(obj["BMI"], obj["PhysHlth"], color="magenta", s=200, edgecolors="black", linewidths=1.2, zorder=10,
                   label=f"Объект {obj.name}, кластер {labels[selected_position]}")
    ax.set(title=title, xlabel="BMI – индекс массы тела", ylabel="PhysHlth – дни плохого физического здоровья")
    ax.legend(fontsize=8)


# %% [markdown]
# ## 1. Выбор признаков и формирование матрицы X
#
# Выбираем признаки, описывающие возраст, состояние здоровья и активность:
# - BMI – индекс массы тела;
# - Age – возрастная категория, упорядоченные коды 1–13;
# - GenHlth – самооценка здоровья, от 1 (отличное) до 5 (плохое);
# - PhysHlth, MentHlth – количество дней плохого физического
#   и психического здоровья за последние 30 дней;
# - HighBP, HighChol – наличие повышенного давления и холестерина;
# - PhysActivity – наличие физической активности за последние 30 дней.
#
# Diabetes_binary – метка класса, в X не включается.
# Признаки выбраны по смыслу цели исследования, без использования метки.

# %%
data = pd.read_csv("diabetes_binary_health_indicators_BRFSS2015.csv")
features = ["BMI", "Age", "GenHlth", "PhysHlth", "MentHlth", "HighBP", "HighChol", "PhysActivity"]
X = data[features].copy()
data.head()

# %% [markdown]
# ## 2. Проверка пропусков и категориальных данных
# %%
print("Пропуски в X:")
print(X.isna().sum())
X = X.dropna()

# %% [markdown]
# ## 3. Нормализация MinMaxScaler

# %%
X = X.sample(n=min(MAX_CLUSTERING_ROWS, len(X)), random_state=RANDOM_STATE)
X_scaled = MinMaxScaler().fit_transform(X)
print(f"Матрица для кластеризации: {X.shape[0]} объектов, {X.shape[1]} признаков")

# %% [markdown]
# ## 4. Метод локтя и кластеризация K-means

# %%
ks = np.arange(1, K_MAX + 1)
models = {}
with threadpool_limits(limits=1):
    for k in ks:
        models[k] = KMeans(n_clusters=int(k), n_init=10, random_state=RANDOM_STATE).fit(X_scaled)

inertia = np.array([models[k].inertia_ for k in ks])
k_kmeans = 6
kmeans = models[k_kmeans]
labels_kmeans = kmeans.labels_

fig, ax = plt.subplots(figsize=(7, 4))
ax.plot(ks, inertia, "o-")
ax.set(title="Метод локтя", xlabel="Количество кластеров k", ylabel="WCSS")
ax.set_xticks(ks)
fig.tight_layout()
plt.show()
print(f"K-means: выбрано {k_kmeans} кластеров")

# %% [markdown]
# ## 5. Визуализация результатов K-means
#
# Используем два признака из X: BMI и PhysHlth в исходном масштабе.
# Кластеры построены по всем восьми нормализованным признакам,
# поэтому их проекции на плоскость могут перекрываться.

# %%
fig, ax = plt.subplots(figsize=(8, 5))
plot_clusters(ax, labels_kmeans, f"K-means: {k_kmeans} кластеров")
fig.tight_layout()
plt.show()

# %% [markdown]
# ## 6. Иерархическая кластеризация и дендрограмма
#
# Применяем восходящую кластеризацию методом Уорда с евклидовым
# расстоянием: объединяем кластеры с минимальным приростом
# внутрикластерной суммы квадратов.
# Среди разбиений на 2–10 кластеров выбираем наибольший промежуток
# между последовательными высотами слияний. Разрез дендрограммы
# проводим посередине этого промежутка. Это эвристика по дендрограмме,
# а не гарантия единственного оптимального разбиения.
# Для читаемости показываем последние слияния: числа в скобках
# обозначают количество объектов в свёрнутой ветви.

# %%
Z = linkage(X_scaled, method="ward", metric="euclidean")
heights = Z[-K_MAX:, 2]
gap_position = int(np.argmax(np.diff(heights)))
cut_height = 19
labels_hierarchical = fcluster(Z, t=cut_height, criterion="distance") - 1
k_hierarchical = len(np.unique(labels_hierarchical))

fig, ax = plt.subplots(figsize=(10, 5))
dendrogram(Z, truncate_mode="lastp", p=30, color_threshold=cut_height, ax=ax)
ax.axhline(cut_height, color="red", linestyle="--", label=f"Разрез: {k_hierarchical} кластеров")
ax.set(title="Дендрограмма: метод Уорда", xlabel="Объекты / свёрнутые ветви", ylabel="Высота слияния (Ward)")
ax.legend()
fig.tight_layout()
plt.show()
print(f"Иерархическая кластеризация: выбрано {k_hierarchical} кластеров")

# %% [markdown]
# ## 7. Визуализация иерархической кластеризации

# %%
fig, ax = plt.subplots(figsize=(8, 5))
plot_clusters(ax, labels_hierarchical, f"Метод Уорда: {k_hierarchical} кластеров")
fig.tight_layout()
plt.show()

# %% [markdown]
# ## 8. Метрики качества, силуэты кластеров и вывод

# %%
partitions = {"K-means": labels_kmeans, "Ward": labels_hierarchical}
metrics = []
fig, axes = plt.subplots(1, 2, figsize=(12, 6), sharex=True)

for ax, (method, labels) in zip(axes, partitions.items()):
    with threadpool_limits(limits=1), config_context(working_memory=128):
        scores = silhouette_samples(X_scaled, labels)
    mean_score = scores.mean()
    metrics.append({"Метод": method, "Кластеров": len(np.unique(labels)), "Силуэт": mean_score,
                    "Дэвис–Болдин": davies_bouldin_score(X_scaled, labels)})
    cluster_quality = pd.DataFrame({"Кластер": labels, "Силуэт": scores})
    print(f"\n{method}: качество отдельных кластеров")
    print(cluster_quality.groupby("Кластер")["Силуэт"].agg(Количество="size", Средний_силуэт="mean",
                                                           Доля_отрицательных=lambda values: (values < 0).mean()).round(
        4))

    bottom = 0
    for cluster in np.unique(labels):
        values = np.sort(scores[labels == cluster])
        ax.fill_betweenx(np.arange(bottom, bottom + len(values)), 0, values)
        ax.text(-0.08, bottom + len(values) / 2, str(cluster))
        bottom += len(values) + 50
    ax.axvline(mean_score, color="red", linestyle="--", label=f"Среднее: {mean_score:.3f}")
    ax.set(title=f"Силуэты: {method}", xlabel="Коэффициент силуэта", ylabel="Объекты по кластерам", xlim=(-0.2, 1),
           yticks=[])
    ax.legend()

fig.tight_layout()
plt.show()
quality = pd.DataFrame(metrics).set_index("Метод")
print("\nСравнение методов:")
print(quality.round(4))

best_silhouette = quality["Силуэт"].idxmax()
best_db = quality["Дэвис–Болдин"].idxmin()

# %% [markdown]
# ## 9. Выбор и выделение конкретного объекта

# %%
selected_position = 0
print(f"\nОбъект с индексом {X.index[selected_position]} в исходном датасете:")
print(X.iloc[selected_position])
print(f"Кластер K-means: {labels_kmeans[selected_position]}; "
      f"кластер Ward: {labels_hierarchical[selected_position]}")

fig, axes = plt.subplots(1, 2, figsize=(13, 5))
for ax, (method, labels) in zip(axes, partitions.items()):
    plot_clusters(ax, labels, method, selected_position)
fig.tight_layout()
plt.show()
