![alt text](diagrams/CR-1.png)

Изменены `frontend/src/components/Dashboard.tsx`: расширен <div> poll-card, `frontend/src/services/DataService.ts`: useState для DeletePoll, DeleteError, `backend/src/api/routes/polls.py`: обработка повтроного удаления опроса на poll.is_deleted на ошибку 410