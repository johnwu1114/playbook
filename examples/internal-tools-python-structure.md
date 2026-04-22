# 範例：Python FastAPI 專案結構

```
src/
├── main.py                  # FastAPI app entry
├── config.py                # pydantic-settings
├── routers/                 # API 路由
│   ├── orders.py
│   └── health.py
├── services/                # 業務邏輯
│   └── order_service.py
├── models/                  # Pydantic models
│   ├── request.py
│   └── response.py
├── clients/                 # 外部 API client
│   └── gitlab_client.py
└── utils/
    └── logging.py
tests/
├── conftest.py
├── test_orders.py
└── test_health.py
```
