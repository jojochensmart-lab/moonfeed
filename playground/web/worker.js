import { parse_feed } from './moonfeed.mjs';
self.onmessage = ({ data }) => {
  try { self.postMessage({ result: parse_feed(data.source, data.format) }); }
  catch (error) { self.postMessage({ failure: String(error) }); }
};
