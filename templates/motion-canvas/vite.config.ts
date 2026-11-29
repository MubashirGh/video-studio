import {defineConfig} from 'vite';
import mc from '@motion-canvas/vite-plugin';
// Render with the built-in image-sequence exporter, then encode with the system ffmpeg (not @motion-canvas/ffmpeg).
const motionCanvas = ((mc as any).default ?? mc) as typeof mc;
export default defineConfig({plugins: [motionCanvas()]});
