import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

pd.set_option('display.max_columns', None)
pd.set_option('display.max_rows', None)

#статический анализ
df = pd.read_csv("spotify-tracks-dataset.csv")
print(df.head())

plt.hist(df["danceability"], edgecolor="black")
plt.title("Распределение танцевальности песен")
plt.xlabel("Danceability")
plt.ylabel("Частота")
plt.show()

# Фильтрация треков с показателем danceability от 0.8 до 1.0 включительно
range_tracks = df[df["danceability"].between(0.9, 1.0)]

# Вывод первых 5 найденных треков
print(range_tracks[["artists", "track_name", "track_genre", "danceability"]])

mean = df["danceability"].mean()
median = df["danceability"].median()

print("Среднее значение:", mean)
print("Медиана: ", median)

plt.boxplot(df["danceability"])
plt.title("Box plot показателя danceability")
plt.ylabel("danceability")
plt.show()

print(df["danceability"].describe())

grouped = df.groupby("track_genre")["danceability"].mean()

print(grouped)