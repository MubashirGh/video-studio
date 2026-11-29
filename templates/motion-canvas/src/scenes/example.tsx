import {makeScene2D, Txt, Circle} from '@motion-canvas/2d';
import {createRef, all} from '@motion-canvas/core';
export default makeScene2D(function* (view) {
  const t = createRef<Txt>(); const c = createRef<Circle>();
  view.add(<><Circle ref={c} size={0} stroke={'#0E8A5F'} lineWidth={8} /><Txt ref={t} text={'مرحبا'} fontFamily={'Cairo'} fontSize={120} fill={'#0F2A1F'} opacity={0} /></>);
  yield* all(t().opacity(1, 0.6), c().size(520, 0.8));
});
