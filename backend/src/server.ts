import express, { Request, Response, NextFunction } from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import apiRoutes from './routes';

dotenv.config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middlewares
app.use(
  cors({
    origin: '*', // Permitir acesso pelo emulador Android e dispositivos locais
    methods: ['GET', 'POST', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
  })
);

app.use(express.json({ limit: '1mb' }));

// Middleware de privacidade estrita: registra apenas o endpoint e método, sem expor payloads de saúde
app.use((req: Request, _res: Response, next: NextFunction) => {
  if (process.env.NODE_ENV !== 'test') {
    const timestamp = new Date().toISOString();
    console.log(`[${timestamp}] ${req.method} ${req.path}`);
  }
  next();
});

// Endpoint de Health Check
app.get('/health', (_req: Request, res: Response) => {
  res.json({
    status: 'online',
    service: 'Orientação em Saúde SUS API',
    disclaimer:
      'Sistema informativo e de orientação geoespacial. Não armazena prontuários nem dados pessoais de saúde.',
    timestamp: new Date().toISOString(),
  });
});

// Rotas da API
app.use('/api', apiRoutes);

// Rota 404
app.use((_req: Request, res: Response) => {
  res.status(404).json({
    success: false,
    error: 'Recurso não encontrado.',
  });
});

// Middleware Global de Tratamento de Erros
app.use((err: Error, _req: Request, res: Response, _next: NextFunction) => {
  console.error('Erro não tratado na aplicação:', err);
  res.status(500).json({
    success: false,
    error: 'Ocorreu um erro interno no servidor. Tente novamente mais tarde.',
  });
});

// Inicialização do Servidor
if (process.env.NODE_ENV !== 'test') {
  app.listen(PORT, () => {
    console.log(`🚀 Servidor backend rodando na porta ${PORT}`);
    console.log(`📍 Health Check: http://localhost:${PORT}/health`);
    console.log(`🏥 Rotas de Orientação: http://localhost:${PORT}/api/guidance/symptoms`);
    console.log(`🗺️  Rotas de Unidades: http://localhost:${PORT}/api/units/nearby`);
  });
}

export default app;
