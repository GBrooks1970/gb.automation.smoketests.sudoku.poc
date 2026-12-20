FROM mcr.microsoft.com/dotnet/sdk:10.0@sha256:212fe4cb74627d5adf9817a4088906ae3edff1bd853bb27565d4b46731efe61e

WORKDIR /workspace

ENV NUGET_PACKAGES=/workspace/.nuget/packages

RUN useradd -m -s /bin/bash appuser \
    && mkdir -p /workspace/.nuget/packages \
    && chown -R appuser:appuser /workspace

USER appuser

COPY --chown=appuser:appuser DemoApp003.CSharp.SpecFlow.sln ./
COPY --chown=appuser:appuser app_src/*.csproj app_src/
COPY --chown=appuser:appuser app_src/packages.lock.json app_src/
COPY --chown=appuser:appuser tests/*.csproj tests/
COPY --chown=appuser:appuser tests/packages.lock.json tests/
COPY --chown=appuser:appuser tests/component/*.csproj tests/component/
COPY --chown=appuser:appuser tests/component/packages.lock.json tests/component/
COPY --chown=appuser:appuser tooling/performance/*.csproj tooling/performance/
COPY --chown=appuser:appuser tooling/performance/packages.lock.json tooling/performance/
RUN dotnet restore --locked-mode

COPY --chown=appuser:appuser . .

CMD ["bash", "./tooling/verify.sh"]
