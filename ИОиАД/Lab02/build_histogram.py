import matplotlib.pyplot as plt

def build_histogram(df, df_modified):
    # Оптимизируем размер холста под пропорции экрана
    plt.figure(figsize=(14, 10))

    # -----------------------------
    # 1. Mean
    # -----------------------------

    plt.subplot(3, 2, 1)
    plt.hist(
        df["daily_social_media_time"].dropna(),
        bins=20
    )
    plt.title("До обработки — Mean")
    plt.xlabel("Daily Social Media time")
    plt.ylabel("Частота")

    plt.subplot(3, 2, 2)
    plt.hist(
        df_modified["daily_social_media_time"],
        bins=20
    )
    plt.title("После обработки — Mean")
    plt.xlabel("Media time")
    plt.ylabel("Частота")

    # -----------------------------
    # 2. Median
    # -----------------------------

    plt.subplot(3, 2, 3)
    plt.hist(
        df["stress_level"].dropna(),
        bins=20
    )
    plt.title("До обработки — Median")
    plt.xlabel("Stress level")
    plt.ylabel("Частота")

    plt.subplot(3, 2, 4)
    plt.hist(
        df_modified["stress_level"],
        bins=20
    )
    plt.title("После обработки — Median")
    plt.xlabel("Stress level")
    plt.ylabel("Частота")

    # -----------------------------
    # 3. KNN
    # -----------------------------

    plt.subplot(3, 2, 5)
    plt.hist(
        df["screen_time_before_sleep"].dropna(),
        bins=20
    )
    plt.title("До обработки — KNN")
    plt.xlabel("Screen time before sleep")
    plt.ylabel("Частота")

    plt.subplot(3, 2, 6)
    plt.hist(
        df_modified["screen_time_before_sleep"],
        bins=20
    )
    plt.title("После обработки — KNN")
    plt.xlabel("Screen time before sleep")
    plt.ylabel("Частота")

    # Увеличиваем вертикальный (h_pad) и горизонтальный (w_pad) отступы
    plt.tight_layout(h_pad=3.0, w_pad=2.0)
    plt.show()