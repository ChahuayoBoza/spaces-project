// Global type declarations
declare module 'supertest' {
  import { Request, Response } from 'express';
  
  interface Test extends Request {
    expect(status: number): Test;
    expect(fn: (res: Response) => void): Test;
    end(callback?: (err: any, res: Response) => void): Test;
  }
  
  function request(app: any): Test;
  export = request;
}
