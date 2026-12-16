# Runs the published npm package; this repository holds no source code.
FROM node:22-slim
RUN npm install -g edimind-mcp@latest
CMD ["edimind-mcp"]
