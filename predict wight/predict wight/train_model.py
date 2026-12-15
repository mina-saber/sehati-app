import joblib, pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.ensemble import HistGradientBoostingRegressor
from sklearn.impute import SimpleImputer
from sklearn.linear_model import Ridge
from sklearn.metrics import mean_absolute_error
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler

d = pd.read_csv("weight_training_data_v2.csv")
drop = ["user_id", "snapshot_day", "split", "actual_future_weight_kg", "weight_delta_kg"]
X, y = d.drop(columns=drop), d.weight_delta_kg
cat = ["biological_sex", "activity_level"]
num = [c for c in X if c not in cat]
tr, va, te = (d.split == s for s in ("train", "val", "test"))

def pipe(model):
    pre = ColumnTransformer([
        ("cat", OneHotEncoder(handle_unknown="ignore"), cat),
        ("num", make_pipeline(SimpleImputer(strategy="median"), StandardScaler()), num)])
    return make_pipeline(pre, model)

models = {"ridge": pipe(Ridge()),
          "gbm": pipe(HistGradientBoostingRegressor(learning_rate=.05, max_iter=400, random_state=0))}
for name, m in models.items():
    m.fit(X[tr], y[tr])
    models[name] = (mean_absolute_error(y[va], m.predict(X[va])), m)
    print(name, "val MAE", round(models[name][0], 3))
best = min(models, key=lambda k: models[k][0])
m = models[best][1]
print("best:", best, "| test MAE", round(mean_absolute_error(y[te], m.predict(X[te])), 3),
      "| zero-change MAE", round(y[te].abs().mean(), 3))
joblib.dump({"model": m, "features": list(X.columns)}, "weight_model.joblib")
