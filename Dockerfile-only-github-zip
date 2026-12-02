# Railway builds this Dockerfile from your GitHub repository.
# Keep app-source.zip beside this Dockerfile in the repository root.

FROM python:3.12-slim AS extract

WORKDIR /tmp/extract
COPY app-source.zip /tmp/app-source.zip

# Python's ZIP reader avoids the unzip CLI's strict checks on directory entries.
# It validates file contents, blocks path traversal, and extracts the project.
RUN python -c 'import zipfile,pathlib,shutil; z=zipfile.ZipFile("/tmp/app-source.zip"); bad=z.testzip(); assert bad is None, f"Corrupt ZIP member: {bad}"; root=pathlib.Path("/tmp/unpacked"); root.mkdir(); names=z.namelist(); assert names, "app-source.zip is empty"; [(_ for _ in ()).throw(Exception("Unsafe ZIP path: "+n)) for n in names if pathlib.PurePosixPath(n).is_absolute() or ".." in pathlib.PurePosixPath(n).parts]; z.extractall(root); candidates=list(root.rglob("package.json")); assert candidates, "No package.json found inside app-source.zip"; package=candidates[0]; shutil.copytree(package.parent,"/app",dirs_exist_ok=True)'

FROM node:20-bookworm

WORKDIR /app

# Copy the extracted project into the Node image.
COPY --from=extract /app/ ./

ENV NODE_ENV=production
ENV PORT=3000

# Install the application's dependencies.
RUN npm install --omit=dev --no-audit --no-fund

EXPOSE 3000

CMD ["npm", "start"]
