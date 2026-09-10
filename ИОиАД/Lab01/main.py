from turtledemo.penrose import dart

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

array_2d = np.random.randint(0, 10, size=(4,5))

print("Двумерный массив: ")
print(array_2d)

arr1, arr2 = np.array_split(array_2d,  2)
print("Массив 1")
print(arr1)
print("Массив 2")
print(arr2)

value = 6
found = arr1[arr1 == value]
print("\nНайденные элементы: ", found)

count = np.sum(arr1 == value)
print("Количество элементов, равных 6:", count)

#pandas

arr3 = [1, 2, 3, 4, 5]
arr4 = [6, 7, 8, 9, 10]

series1 = pd.Series()
series2 = pd.Series()

series3 = series1 + series2
series4 = series1 - series2
series5 = series1 * series2
series6 = series1 / series2

print(series3)
print(series4)
print(series5)
print(series6)

df1 = pd.DataFrame([arr3, arr4])
df1.columns = ["A", "B", "C", "D", "E"]
print(df1)

print("Удаление строки")
df1 = df1.drop(0)
print(df1)

print("Удаление столбца")
df1 = df1.drop("C", axis=1)
print(df1)

print("Размер dataframe")
print(df1.shape)
print(df1)

print("Элементы, равные 6")
print(df1[df1 == value])


df = pd.read_csv("spotify-tracks-dataset.csv")
print(df.head())

plt.hist(df["danceability"], bins=10, edgecolor="black")
plt.title("Распределение танцевальности песен")
plt.xlabel("Danceability")
plt.ylabel("Частота")

plt.show()

mean = df["danceability"].mean()
median = df["danceability"].median()

print("Среднее значение:", mean)
print("Медиана: ", median)

plt.boxplot(df["danceability"].dropna())
plt.title("Box plot показателя danceability")
plt.ylabel("danceability")
plt.show()

print(df["danceability"].describe())

grouped = df.groupby("track_genre")["danceability"].mean()

print(grouped)