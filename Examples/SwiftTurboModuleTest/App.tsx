import { useEffect, useState } from 'react';
import { Button, StyleSheet, Text, View } from 'react-native';
import Calc from './NativeCalc';

function App() {
  const [result, setResult] = useState('Tap a button');

  const run = async (name: string, fn: () => unknown) => {
    try {
      setResult(`${name}: ${JSON.stringify(await fn())}`);
    } catch (e) {
      setResult(`${name} failed: ${String(e)}`);
    }
  };

  // Self-test: call every method once at launch and log the results.
  useEffect(() => {
    (async () => {
      try {
        console.log('[SelfTest] add(2, 3) =', Calc.add(2, 3));
        Calc.log('Hello from JS');
        console.log('[SelfTest] log sent');
        console.log('[SelfTest] load =', await Calc.load('https://example.com'));
      } catch (e) {
        console.log('[SelfTest] failed:', String(e));
      }
    })();
  }, []);

  return (
    <View style={styles.container}>
      <Text style={styles.title}>SwiftTurboModule</Text>
      <Button title="add(2, 3)  sync" onPress={() => run('add', () => Calc.add(2, 3))} />
      <Button title="log('Hello')  async" onPress={() => run('log', () => Calc.log('Hello from JS'))} />
      <Button title="load('https://example.com')  Promise" onPress={() => run('load', () => Calc.load('https://example.com'))} />
      <Text testID="result" style={styles.result}>{result}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 24, paddingTop: 80, gap: 12, backgroundColor: '#fff' },
  title: { fontSize: 24, fontWeight: '600', marginBottom: 12 },
  result: { marginTop: 24, fontSize: 16, fontFamily: 'Menlo' },
});

export default App;
