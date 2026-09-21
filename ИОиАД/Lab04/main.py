import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from sklearn.tree import plot_tree

from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler

from sklearn.tree import DecisionTreeClassifier
from sklearn.neighbors import KNeighborsClassifier

from sklearn.metrics import (accuracy_score, balanced_accuracy_score, recall_score, f1_score, confusion_matrix,
                             ConfusionMatrixDisplay, precision_score)

pd.set_option('display.max_columns', None)

TARGET = "HeartDiseaseorAttack"

df = pd.read_csv("heart_disease_health_indicators_BRFSS2015.csv")
df = df.astype("int32")
print(df.head())

X = df.drop(columns=[TARGET])
y = df[TARGET]

print("\nПризнаки модели:")
print(X.columns.tolist())

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42, stratify=y)

X_fit, X_validation, y_fit, y_validation = train_test_split(X_train, y_train, test_size=0.2, random_state=42,
                                                            stratify=y_train)

tree_depths = [2, 3, 4, 5, 6, 7, 8, 10, 12, 15, 20]
tree_accuracies = []
tree_errors = []

for depth in tree_depths:
    model = DecisionTreeClassifier(max_depth=depth, random_state=42)

    model.fit(X_fit, y_fit)

    validation_predictions = model.predict(X_validation)
    accuracy = accuracy_score(y_validation, validation_predictions)

    tree_accuracies.append(accuracy)
    tree_errors.append(1 - accuracy)

best_depth_index = int(np.argmax(tree_accuracies))
best_depth = tree_depths[best_depth_index]

print("Результаты подбора глубины дерева:")

for depth, accuracy in zip(tree_depths, tree_accuracies):
    print(f"max_depth = {depth:2d}, "
          f"accuracy = {accuracy:.4f}, "
          f"error = {1 - accuracy:.4f}")

print("\nЛучшая глубина дерева:", best_depth)
print("Лучшая точность дерева на валидационной выборке:", round(tree_accuracies[best_depth_index], 4))

# стандартизация данных для knn
scaler_validation = StandardScaler()

X_fit_scaled = scaler_validation.fit_transform(X_fit)
X_validation_scaled = scaler_validation.transform(X_validation)

neighbors_values = [3, 5, 7, 9, 11, 15]

knn_accuracies = []
knn_errors = []

for neighbors_count in neighbors_values:
    model = KNeighborsClassifier(n_neighbors=neighbors_count, n_jobs=-1)

    model.fit(X_fit_scaled, y_fit)

    validation_predictions = model.predict(X_validation_scaled)

    accuracy = accuracy_score(y_validation, validation_predictions)

    knn_accuracies.append(accuracy)
    knn_errors.append(1 - accuracy)

best_neighbors_index = int(np.argmax(knn_accuracies))
best_neighbors_count = neighbors_values[best_neighbors_index]

print("\nРезультаты подбора количества соседей:")

for neighbors_count, accuracy in zip(neighbors_values, knn_accuracies):
    print(f"n_neighbors = {neighbors_count:3d}, "
          f"accuracy = {accuracy:.4f}, "
          f"error = {1 - accuracy:.4f}")

print("\nЛучшее количество соседей:", best_neighbors_count)
print("Лучшая точность KNN на валидационной выборке:", round(knn_accuracies[best_neighbors_index], 4))

figure, axes = plt.subplots(nrows=1, ncols=2, figsize=(13, 5))

axes[0].plot(tree_depths, tree_errors, marker="o")

axes[0].set_title("Ошибка дерева решений")
axes[0].set_xlabel("Максимальная глубина дерева")
axes[0].set_ylabel("Ошибка, 1 − accuracy")
axes[0].grid(True)

axes[1].plot(neighbors_values, knn_errors, marker="o")

axes[1].set_title("Ошибка метода k-ближайших соседей")
axes[1].set_xlabel("Количество соседей")
axes[1].set_ylabel("Ошибка, 1 − accuracy")
axes[1].grid(True)

plt.tight_layout()
plt.show()

# лучшие модели

best_tree_model = DecisionTreeClassifier(max_depth=best_depth, random_state=42)

best_tree_model.fit(X_train, y_train)
tree_predictions = best_tree_model.predict(X_test)

scaler_final = StandardScaler()
X_train_scaled = scaler_final.fit_transform(X_train)
X_test_scaled = scaler_final.transform(X_test)
best_knn_model = KNeighborsClassifier(n_neighbors=best_neighbors_count, n_jobs=-1)

best_knn_model.fit(X_train_scaled, y_train)
knn_predictions = best_knn_model.predict(X_test_scaled)
tree_accuracy = accuracy_score(y_test, tree_predictions)
knn_accuracy = accuracy_score(y_test, knn_predictions)
tree_balanced_accuracy = balanced_accuracy_score(y_test, tree_predictions)
knn_balanced_accuracy = balanced_accuracy_score(y_test, knn_predictions)
tree_recall = recall_score(y_test, tree_predictions)
knn_recall = recall_score(y_test, knn_predictions)
tree_f1 = f1_score(y_test, tree_predictions)
knn_f1 = f1_score(y_test, knn_predictions)
tree_precision = precision_score(y_test, tree_predictions)
knn_precision = precision_score(y_test, knn_predictions)

print("\nИТОГОВЫЕ РЕЗУЛЬТАТЫ")

print("\nДерево решений:")
print("Глубина:", best_depth)
print("Accuracy:", round(tree_accuracy, 4))
print("Recall класса 1:", round(tree_recall, 4))
print("F1-score класса 1:", round(tree_f1, 4))
print("Precision класса 1:", round(tree_precision, 4))

print("\nKNN:")
print("Количество соседей:", best_neighbors_count)
print("Accuracy:", round(knn_accuracy, 4))
print("Recall класса 1:", round(knn_recall, 4))
print("F1-score класса 1:", round(knn_f1, 4))
print("Precision класса 1:", round(knn_precision, 4))

tree_confusion_matrix = confusion_matrix(y_test, tree_predictions)

knn_confusion_matrix = confusion_matrix(y_test, knn_predictions)

print("\nМатрица ошибок дерева решений:")
print(tree_confusion_matrix)

print("\nМатрица ошибок KNN:")
print(knn_confusion_matrix)

figure, axes = plt.subplots(nrows=1, ncols=2, figsize=(11, 4))

ConfusionMatrixDisplay(confusion_matrix=tree_confusion_matrix, display_labels=[0, 1]).plot(ax=axes[0], cmap="Blues",
                                                                                           colorbar=False)
axes[0].set_title("Дерево решений")
ConfusionMatrixDisplay(confusion_matrix=knn_confusion_matrix, display_labels=[0, 1]).plot(ax=axes[1], cmap="Greens",
                                                                                          colorbar=False)
axes[1].set_title("KNN")

plt.tight_layout()
plt.show()

plt.figure(figsize=(28, 14))
plot_tree(best_tree_model, feature_names=X.columns, class_names=["Нет заболевания", "Есть заболевание"], filled=True,
          rounded=True, impurity=True, proportion=False, fontsize=9)

plt.title("Дерево решений для прогнозирования заболевания сердца\n"
          "Показаны первые три уровня")

plt.tight_layout()

# Сохранение изображения
plt.savefig("decision_tree.png", dpi=300, bbox_inches="tight")
