import numpy as np
import pandas as pd

array_2d = np.random.randint(0, 10, size=(4,5))

print("Двумерный массив: ")
print(array_2d)

arr1, arr2 = np.array_split(array_2d,  2)
print("Массив 1: ")
print(arr1)
print("Массив 2: ")
print(arr2)

value = 6
found = arr1[arr1 == value]
print("\nНайденные элементы: ", found)

count = np.sum(arr1 == value)
print("Количество элементов, равных 6:", count)

#pandas

arr3 = np.array([1, 2, 3, 4, 5])

series1 = pd.Series(arr3)

print("Объект series: ")
print(series1)
print(series1 + 2)
print(series1 - 2)
print(series1 * 2)
print(series1 / 2)
print(series1 ** 2)

arr4 = np.array([6, 7, 8, 9, 10])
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

print("Элементы, равные 6")
print(df1[df1 == value])

