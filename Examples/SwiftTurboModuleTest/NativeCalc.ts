import { TurboModuleRegistry, type TurboModule } from 'react-native';

interface Calc extends TurboModule {
  add(a: number, b: number): number;
  log(message: string): void;
  load(url: string): Promise<string>;
}

export default TurboModuleRegistry.getEnforcing<Calc>('Calc');
