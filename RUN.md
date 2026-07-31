# Quick Start Commands

You will need to open **two separate terminal windows**.

## Terminal 1 (Backend)
Run these commands one by one to start the backend server:

```cmd
cd backend
.venv\Scripts\activate
uvicorn app.main:app --reload
```

## Terminal 2 (Frontend)
Run these commands one by one to start the website:

```cmd
cd frontend
npm run dev
```

Once both are running, open your web browser and go to: **http://localhost:5173**
