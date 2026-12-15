from pathlib import Path

import joblib
import numpy as np
import pandas as pd
import streamlit as st
from sklearn.compose import ColumnTransformer
from sklearn.ensemble import HistGradientBoostingRegressor
from sklearn.impute import SimpleImputer
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler


st.set_page_config(
    page_title="توقع تغيّر الوزن",
    page_icon="⚖️",
    layout="wide",
)

APP_DIR = Path(__file__).resolve().parent
DATA_PATH = APP_DIR / "weight_training_data_big.csv.gz"
MODEL_PATH = APP_DIR / "weight_model.joblib"
TARGET = "weight_delta_kg"
EXCLUDED_FEATURES = {
    "user_id",
    "snapshot_day",
    "split",
    "actual_future_weight_kg",
    TARGET,
}

FIELD_LABELS = {
    "age": "العمر (سنة)",
    "biological_sex": "الجنس",
    "height_cm": "الطول (سم)",
    "activity_level": "مستوى النشاط",
    "current_weight_kg": "الوزن الحالي (كجم)",
    "weight_avg_7d_kg": "متوسط الوزن خلال 7 أيام (كجم)",
    "weight_trend_7d_kg": "اتجاه الوزن خلال 7 أيام (كجم)",
    "horizon_days": "مدة التوقع (يوم)",
    "target_weight_kg": "الوزن المستهدف (كجم)",
    "daily_calorie_target": "السعرات المستهدفة يوميًا",
    "maintenance_tdee_kcal": "سعرات الحفاظ على الوزن يوميًا",
    "calorie_deficit_kcal": "العجز الحراري المخطط يوميًا",
    "logged_days_count": "أيام تسجيل الطعام",
    "avg_daily_calories": "متوسط السعرات اليومية",
    "avg_protein_g": "متوسط البروتين (جم/يوم)",
    "avg_carbs_g": "متوسط الكربوهيدرات (جم/يوم)",
    "avg_fat_g": "متوسط الدهون (جم/يوم)",
    "avg_burned_calories": "متوسط السعرات المحروقة يوميًا",
    "avg_active_minutes": "متوسط دقائق النشاط يوميًا",
    "avg_steps": "متوسط الخطوات يوميًا",
    "daily_deficit_kcal": "متوسط العجز اليومي الفعلي",
}


@st.cache_resource(show_spinner=False)
def load_or_train_model():
    if not DATA_PATH.exists():
        raise FileNotFoundError(
            f"ملف البيانات غير موجود: {DATA_PATH}. ضع ملف البيانات بجانب app.py."
        )

    data = pd.read_csv(DATA_PATH, compression="gzip")
    feature_columns = [
        column for column in data.columns if column not in EXCLUDED_FEATURES
    ]

    if MODEL_PATH.exists():
        saved = joblib.load(MODEL_PATH)
        if saved.get("features") == feature_columns:
            return saved["model"], data, feature_columns

    train_val = data["split"].isin(["train", "val"])
    if not train_val.any():
        raise ValueError("لم أجد صفوف train أو val لتجهيز النموذج.")

    categorical_features = (
        data[feature_columns]
        .select_dtypes(include=["object", "category", "string"])
        .columns.tolist()
    )
    numeric_features = [
        column for column in feature_columns if column not in categorical_features
    ]

    preprocessor = ColumnTransformer(
        transformers=[
            (
                "numeric",
                make_pipeline(
                    SimpleImputer(strategy="median"),
                    StandardScaler(),
                ),
                numeric_features,
            ),
            (
                "categorical",
                make_pipeline(
                    SimpleImputer(strategy="most_frequent"),
                    OneHotEncoder(handle_unknown="ignore", sparse_output=False),
                ),
                categorical_features,
            ),
        ],
        remainder="drop",
    )
    model = make_pipeline(
        preprocessor,
        HistGradientBoostingRegressor(
            learning_rate=0.08,
            max_iter=150,
            max_leaf_nodes=31,
            l2_regularization=1.0,
            early_stopping=True,
            random_state=42,
        ),
    )
    model.fit(data.loc[train_val, feature_columns], data.loc[train_val, TARGET])
    joblib.dump({"model": model, "features": feature_columns}, MODEL_PATH, compress=3)
    return model, data, feature_columns


def numeric_input(column, training_data, step):
    values = training_data[column].dropna()
    low = float(values.min())
    high = float(values.max())
    default = float(values.median())
    is_integer = pd.api.types.is_integer_dtype(training_data[column].dtype)

    if is_integer:
        return st.number_input(
            FIELD_LABELS[column],
            min_value=int(low),
            max_value=int(high),
            value=int(round(default)),
            step=int(step),
        )

    return st.number_input(
        FIELD_LABELS[column],
        min_value=low,
        max_value=high,
        value=default,
        step=float(step),
        format="%.1f",
    )


st.title("⚖️ توقع تغيّر الوزن")
st.markdown(
    "أدخل بياناتك للحصول على **تقدير إحصائي** لتغيّر الوزن خلال المدة المحددة، "
    "استنادًا إلى نموذج تعلّم من بيانات التدريب."
)
st.info(
    "هذا التقدير للتعلّم والاستكشاف فقط، وليس نصيحة طبية أو ضمانًا لنتيجة فعلية."
)

with st.spinner("جارٍ تحميل البيانات وتجهيز النموذج لأول مرة..."):
    model, data, feature_columns = load_or_train_model()

training_data = data.loc[data["split"].isin(["train", "val"])]
st.caption(
    f"النموذج: Hist. Gradient Boosting · البيانات: {len(data):,} سجل · "
    "يتم حفظ النموذج بعد التجهيز لتسريع التشغيل التالي."
)

with st.form("prediction_form"):
    st.subheader("البيانات الشخصية")
    personal_left, personal_right = st.columns(2)
    with personal_left:
        age = numeric_input("age", training_data, 1)
        sex_options = sorted(training_data["biological_sex"].dropna().unique().tolist())
        biological_sex = st.selectbox(
            FIELD_LABELS["biological_sex"],
            sex_options,
        )
        height_cm = numeric_input("height_cm", training_data, 0.5)
    with personal_right:
        activity_options = sorted(
            training_data["activity_level"].dropna().unique().tolist()
        )
        activity_level = st.selectbox(
            FIELD_LABELS["activity_level"],
            activity_options,
        )
        logged_days_count = numeric_input(
            "logged_days_count", training_data, 1
        )
        avg_steps = numeric_input("avg_steps", training_data, 100)

    st.subheader("الوزن والمدة")
    weight_left, weight_right = st.columns(2)
    with weight_left:
        current_weight_kg = numeric_input(
            "current_weight_kg", training_data, 0.1
        )
        weight_avg_7d_kg = numeric_input(
            "weight_avg_7d_kg", training_data, 0.1
        )
        target_weight_kg = numeric_input(
            "target_weight_kg", training_data, 0.1
        )
    with weight_right:
        horizon_options = sorted(
            training_data["horizon_days"].dropna().unique().tolist()
        )
        horizon_days = st.selectbox(
            FIELD_LABELS["horizon_days"],
            horizon_options,
        )
        trend_missing = st.checkbox(
            "لا أعرف اتجاه الوزن خلال 7 أيام",
            value=False,
        )
        if trend_missing:
            weight_trend_7d_kg = np.nan
            st.caption("سيعالج النموذج هذه القيمة المفقودة تلقائيًا.")
        else:
            weight_trend_7d_kg = numeric_input(
                "weight_trend_7d_kg", training_data, 0.1
            )

    st.subheader("السعرات والتغذية والنشاط")
    activity_left, activity_middle, activity_right = st.columns(3)
    with activity_left:
        daily_calorie_target = numeric_input(
            "daily_calorie_target", training_data, 25
        )
        maintenance_tdee_kcal = numeric_input(
            "maintenance_tdee_kcal", training_data, 25
        )
        calorie_deficit_kcal = numeric_input(
            "calorie_deficit_kcal", training_data, 25
        )
        daily_deficit_kcal = numeric_input(
            "daily_deficit_kcal", training_data, 25
        )
    with activity_middle:
        avg_daily_calories = numeric_input(
            "avg_daily_calories", training_data, 25
        )
        avg_protein_g = numeric_input("avg_protein_g", training_data, 1)
        avg_carbs_g = numeric_input("avg_carbs_g", training_data, 1)
        avg_fat_g = numeric_input("avg_fat_g", training_data, 1)
    with activity_right:
        avg_burned_calories = numeric_input(
            "avg_burned_calories", training_data, 10
        )
        avg_active_minutes = numeric_input(
            "avg_active_minutes", training_data, 1
        )

    submitted = st.form_submit_button(
        "احسب التوقع",
        type="primary",
        use_container_width=True,
    )

if submitted:
    input_values = {
        "age": age,
        "biological_sex": biological_sex,
        "height_cm": height_cm,
        "activity_level": activity_level,
        "current_weight_kg": current_weight_kg,
        "weight_avg_7d_kg": weight_avg_7d_kg,
        "weight_trend_7d_kg": weight_trend_7d_kg,
        "horizon_days": horizon_days,
        "target_weight_kg": target_weight_kg,
        "daily_calorie_target": daily_calorie_target,
        "maintenance_tdee_kcal": maintenance_tdee_kcal,
        "calorie_deficit_kcal": calorie_deficit_kcal,
        "logged_days_count": logged_days_count,
        "avg_daily_calories": avg_daily_calories,
        "avg_protein_g": avg_protein_g,
        "avg_carbs_g": avg_carbs_g,
        "avg_fat_g": avg_fat_g,
        "avg_burned_calories": avg_burned_calories,
        "avg_active_minutes": avg_active_minutes,
        "avg_steps": avg_steps,
        "daily_deficit_kcal": daily_deficit_kcal,
    }
    input_data = pd.DataFrame(
        [{column: input_values[column] for column in feature_columns}]
    )
    predicted_delta = float(model.predict(input_data)[0])
    projected_weight = current_weight_kg + predicted_delta

    st.divider()
    st.subheader("النتيجة التقديرية")
    result_left, result_right = st.columns(2)
    result_left.metric(
        "تغيّر الوزن المتوقع",
        f"{predicted_delta:+.2f} كجم",
        help="القيمة السالبة تعني انخفاضًا متوقعًا، والموجبة تعني ارتفاعًا.",
    )
    result_right.metric(
        "الوزن المتوقع بعد المدة",
        f"{projected_weight:.1f} كجم",
        delta=f"{predicted_delta:+.2f} كجم",
    )
    st.caption(
        f"التوقع للفترة المحددة: {horizon_days} يومًا. "
        "تذكّر أن النتيجة تقدير مبني على البيانات وليست توصية صحية."
    )
