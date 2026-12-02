FROM python:3.12-slim AS extract

WORKDIR /tmp/extract
COPY app-source.zip /tmp/app-source.zip

# Extract only real files. Some ZIP creators write broken explicit folder
# records (for example "backend/"); those records are unnecessary because
# the folders are recreated automatically from each file's path.
RUN python -c 'import zipfile,pathlib,shutil; z=zipfile.ZipFile("/tmp/app-source.zip"); root=pathlib.Path("/tmp/unpacked"); root.mkdir(parents=True,exist_ok=True); files=[i for i in z.infolist() if not i.is_dir() and not i.filename.endswith("/")]; assert files, "app-source.zip contains no files"; [(lambda p,i: (p.parent.mkdir(parents=True,exist_ok=True), shutil.copyfileobj(z.open(i),p.open("wb"))))(root.joinpath(*pathlib.PurePosixPath(i.filename).parts),i) for i in files if not pathlib.PurePosixPath(i.filename).is_absolute() and ".." not in pathlib.PurePosixPath(i.filename).parts]; packages=list(root.rglob("package.json")); assert packages, "No package.json found inside app-source.zip"; shutil.copytree(packages[0].parent,"/app",dirs_exist_ok=True)'

FROM node:20-bookworm

WORKDIR /app
COPY --from=extract /app/ ./

ENV NODE_ENV=production
ENV PORT=3000

RUN npm install --omit=dev --no-audit --no-fund

EXPOSE 3000

CMD ["npm", "start"]
