import { app } from "./server";

const port = process.env.PORT || 3001;

app.listen(port, () => {
  // eslint-disable-next-line no-console
  console.log(`Fable sample server listening on port ${port}`);
});
