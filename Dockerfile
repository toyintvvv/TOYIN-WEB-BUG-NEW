FROM python:3.12-slim AS source-extract

WORKDIR /tmp/source
COPY app-source.zip /tmp/source/app-source.zip

RUN python -c 'import zipfile,pathlib,shutil; z=zipfile.ZipFile("/tmp/source/app-source.zip"); bad=z.testzip(); assert bad is None, f"Corrupt ZIP entry: {bad}"; names=z.namelist(); assert all(not pathlib.PurePosixPath(n).is_absolute() and ".." not in pathlib.PurePosixPath(n).parts for n in names), "Unsafe ZIP path"; z.extractall("/tmp/extracted"); candidates=list(pathlib.Path("/tmp/extracted").rglob("package.json")); assert candidates, "package.json not found in app-source.zip"; package=candidates[0]; shutil.copytree(package.parent,"/app",dirs_exist_ok=True)'

FROM node:20-bookworm

WORKDIR /app

# The full Node image includes Git, required by the wbails-v2 GitHub dependency.
COPY --from=source-extract /app/ ./

ENV NODE_ENV=production
ENV PORT=3000

RUN npm install --omit=dev --no-audit --no-fund

EXPOSE 3000

CMD ["npm", "start"]
