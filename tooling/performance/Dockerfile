FROM node:24-bookworm-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202 AS node-runtime

FROM mcr.microsoft.com/dotnet/sdk:10.0@sha256:212fe4cb74627d5adf9817a4088906ae3edff1bd853bb27565d4b46731efe61e

RUN apt-get update \
    && apt-get install -y --no-install-recommends libatomic1 python3 python3-pip python3-venv \
    && rm -rf /var/lib/apt/lists/*

COPY --from=node-runtime /usr/local/bin/node /usr/local/bin/node
COPY --from=node-runtime /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -sf ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -sf ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

WORKDIR /workspace

ENV NUGET_PACKAGES=/workspace/.nuget/packages \
    VIRTUAL_ENV=/opt/venv \
    PATH="/opt/venv/bin:${PATH}"

RUN useradd -m -s /bin/bash appuser \
    && python3 -m venv /opt/venv \
    && mkdir -p /workspace/.nuget/packages \
    && chown -R appuser:appuser /workspace /opt/venv

USER appuser

COPY --chown=appuser:appuser . .

RUN npm ci --prefix demo-apps/demoapp001-typescript-cypress \
    && python -m pip install -c demo-apps/demoapp002-python-pytest/requirements-test.lock -e "demo-apps/demoapp002-python-pytest[test]" \
    && dotnet restore demo-apps/demoapp003-csharp-specflow/DemoApp003.CSharp.SpecFlow.sln --locked-mode

CMD ["bash", "-lc", "cd demo-apps/demoapp001-typescript-cypress && npm run benchmark && cd ../demoapp002-python-pytest && python -m tooling.performance.benchmark && cd /workspace && dotnet run --project demo-apps/demoapp003-csharp-specflow/tooling/performance/DemoApp003.Performance.csproj --configuration Release"]
