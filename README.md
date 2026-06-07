# Project Code Convention & Linting Guide

## 🎯 프로젝트 목표 (GOAL)
본 프로젝트의 코드 컨벤션 및 정적 분석 환경은 다음 목표를 달성하기 위해 구축되었습니다.

1. **IDE 독립적인 개발 환경 보장**
   * 팀원 각자가 선호하는 에디터(IntelliJ IDEA, Antigravity IDE, VS Code, Cursor 등)를 사용하더라도 코드 품질 및 스타일 규칙을 균일하게 보장합니다.
2. **네이버 코딩 컨벤션 표준 자동 준수**
   * [네이버 핵데이 자바 코딩 컨벤션](https://github.com/naver/hackday-conventions-java)에 맞추어 코드 포맷팅 및 검증을 자동화하고 깔끔한 코드베이스를 유지합니다.
3. **불필요한 Git Conflict 원천 차단**
   * 포맷터의 미세 설정(탭/공백 들여쓰기, 개행 규칙, 임포트 순서, 와일드카드 규칙 등)을 각 IDE별로 100% 동기화하여 에디터 변경에 따른 무의미한 소스 코드 차이(diff)를 방지합니다.
4. **결함 및 보안 취약점 조기 발견**
   * 실시간 에디팅 및 Gradle 로컬 빌드 프로세스 내에서 스타일 및 보안 결함을 자동으로 탐지하여 프로덕션 배포 전에 잠재적 오류를 사전 차단합니다.

---

본 프로젝트는 일관된 코드 품질과 가독성 유지를 위해 **4단계 코드 컨벤션 및 정적 분석 환경**을 구축하여 사용합니다.

특정 IDE에 종속되지 않는 표준 기술(EditorConfig, Gradle, Checkstyle, SonarLint)을 베이스로 구성되어 있어, 팀원 중 누구는 IntelliJ를 쓰고 누구는 VS Code를 사용하더라도 완전히 동일한 개발 환경을 유지할 수 있습니다.

---

## 🛠️ 4단계 컨벤션 및 린트 구성

```mermaid
graph TD
    A[1단계: EditorConfig<br/>에디터 기본 설정] --> B[2단계: Formatter<br/>네이버 핵데이 포맷터]
    B --> C[3단계: Linter - 스타일<br/>네이버 핵데이 Checkstyle]
    C --> D[4단계: Linter - 품질<br/>SonarLint]
```

### 1단계. 에디터 기본 뼈대 맞추기 (EditorConfig)
*   **도구**: `EditorConfig` (프로젝트 루트의 `.editorconfig` 파일)
*   **역할**: 어떤 에디터를 쓰든 들여쓰기 탭 스타일(Tab), 탭 크기(4칸), 문자셋(UTF-8) 등의 기초 편집기 편집 방식을 동일하게 통일합니다.
*   **IDE별 설정 방법**:
    *   **IntelliJ**: 기본 내장되어 있어 추가 설정 없이 자동으로 활성화됩니다.
    *   **VS Code**: `EditorConfig for VS Code` 확장 프로그램 설치가 필요합니다.
*   ➡ **결과**: 모든 개발자가 파일 생성 및 편집 시 완전히 동일한 탭 너비 및 개행 설정을 공유합니다.

### 2단계. 파일 저장 시 자동 정렬 (Formatter)
*   **도구**: `네이버 핵데이 포맷터 (Naver Hackday Formatter)`
*   **역할**: 코드 작성 후 저장(`Cmd+S` / `Ctrl+S`) 시 어노테이션 사이의 빈 줄 제거, 중괄호 정렬 등을 스타일 규칙에 맞춰 자동으로 정렬해 줍니다.
*   **IDE별 설정 방법**:
    *   **IntelliJ**: `.idea/codeStyles/Project.xml`에 정렬 설정이 저장되어 있어, 프로젝트를 열면 **별도 가져오기(Import) 없이 자동으로 네이버 포맷터 스타일이 적용**됩니다.
    *   **VS Code**: 프로젝트를 열 때 추천되는 확장을 설치하면 `.vscode/settings.json`에 의해 자동 포맷터 연동 및 저장 시 정렬(`formatOnSave`)이 즉시 적용됩니다.
*   ➡ **결과**: 어느 에디터에서 포맷팅을 수행하든 동일한 모양의 소스 코드로 변환됩니다.

### 3단계. 코딩 컨벤션 단속 (Linter - 스타일)
*   **도구**: `네이버 핵데이 Checkstyle` (Gradle 빌드 플러그인 및 IDE 확장 연동)
*   **역할**: 포맷터가 건드리지 못하는 상세 문법 규칙(변수명 카멜 케이스 준수 여부, 한 메소드가 100줄을 초과하는지 등)을 정밀 검사합니다. 규칙 위반 시 경고를 띄우거나 빌드를 실패하도록 처리하여 불량 코드가 배포되는 것을 막습니다.
*   **적용 및 설정 방법**:
    *   **공통 (Gradle)**: `build.gradle`에 checkstyle 플러그인을 활성화하고 `rule-config/naver-checkstyle-rules.xml`을 연동합니다. (터미널 빌드 및 CI/CD 최종 검사용)
    *   **IntelliJ**: `Checkstyle-IDEA` 플러그인을 마켓플레이스에서 설치(설치 후 IDE 재시작 필요)하면, 공유된 `.idea/checkstyle-idea.xml` 설정에 의해 **자동으로 네이버 룰셋(Naver Checks)이 감지 및 등록**됩니다.
    *   **VS Code**: 프로젝트 권장 확장인 `Checkstyle for Java`를 설치(설치 후 창 재로드 `Reload Window` 권장)하면 `.vscode/settings.json` 설정에 의해 자동으로 룰셋이 연동됩니다.
*   ➡ **결과**: 모든 에디터 및 빌드 서버에서 규칙 위반 시 동일한 위치에 경고 밑줄을 띄워 줍니다.

### 4단계. 실시간 결함 및 보안 진단 (Linter - 품질)
*   **도구**: `SonarLint` (IDE 확장 프로그램)
*   **역할**: 코딩하는 실시간으로 `NullPointerException` 위험, 자원 해제 누수(close 누락), 하드코딩된 비밀번호 등과 같은 심각한 버그 위험 및 보안 결함을 실시간으로 감시 및 분석합니다.
*   **IDE별 설정 방법**:
    *   **IntelliJ**: 플러그인 마켓플레이스에서 `SonarLint` 공식 플러그인을 설치 및 활성화합니다. (설치 후 IDE 재시작 필요)
    *   **VS Code**: 프로젝트를 열 때 추천되는 `SonarLint` 공식 확장을 설치하면 즉시 활성화됩니다. (설치 후 창 재로드 `Reload Window` 권장)
*   ➡ **결과**: 겉보기가 아닌 내부 실행 흐름상의 잠재적 에러 결함을 동일한 규칙 하에 사전 차단합니다.

---

## 🚀 개발 환경 자동화 설치 (Extensions Setup)

Antigravity IDE / VS Code / Cursor를 사용하는 개발자를 위해 권장 확장 프로그램을 한 번에 자동 설치해 주는 스크립트를 제공합니다. 특히 마켓플레이스에 등록되어 있지 않은 `Checkstyle for Java` 플러그인도 공식 CDN을 통해 우회하여 자동 설치합니다.

*   **macOS / Linux 사용자**:
    ```bash
    chmod +x .vscode/setup.sh && ./.vscode/setup.sh
    ```
*   **Windows 사용자 (PowerShell)**:
    ```powershell
    .\.vscode\setup.ps1
    ```

> [!IMPORTANT]
> 스크립트를 통한 플러그인 설치가 완료된 후, 새 플러그인이 정상 작동할 수 있도록 **IDE를 재시작**하거나 **창 재로드(`Developer: Reload Window`)**를 반드시 실행해 주세요.

---

## 📁 IntelliJ IDEA 공유 폴더 구조 (.idea)

본 프로젝트는 팀원들 간 개발 환경 일관성을 위해 IntelliJ의 설정 폴더인 `.idea` 하위 항목 중 **개인별 로컬 설정을 제외한 협업 환경 파일을 Git 저장소에 커밋**합니다. `.gitignore`에 의해 자동으로 제어되며, 세부 구성 트리는 다음과 같습니다.

```text
naver-cross-ide-java-standards/
└── .idea/
    ├── inspectionProfiles/  (✅ Commit: 실시간 코드 검사 및 경고 수준 설정 - IntelliJ 에디터가 적용)
    ├── runConfigurations/   (✅ Commit: 프로그램 실행 JVM 옵션 및 환경변수 설정 - IntelliJ 실행/디버그기가 적용)
    ├── codeStyles/          (✅ Commit: Project.xml 및 codeStyleConfig.xml 포함. 프로젝트 코드 정렬 스타일 정보 자동 적용)
    ├── rule-config/         (✅ Commit: 네이버 핵데이 Checkstyle 규칙 보관소 - IntelliJ Checkstyle 플러그인이 자동으로 참조)
    ├── checkstyle-idea.xml  (✅ Commit: IntelliJ Checkstyle 플러그인의 네이버 룰셋 자동 등록용 설정 파일)
    ├── externalDependencies.xml (✅ Commit: IntelliJ 필수/권장 플러그인 목록 - 미설치 시 상단 알림 및 설치 링크 제공)
    ├── compiler.xml         (✅ Commit: Java 컴파일러 빌드 설정 - IntelliJ 빌드 시스템이 적용)
    ├── gradle.xml           (✅ Commit: Gradle 프로젝트 연동 및 JVM 도구 경로 - IntelliJ Gradle 플러그인이 적용)
    └── workspace.xml        (❌ Ignore: 개인 창 위치, 최근 열어본 파일 등 로컬 이력 - 개발자 로컬 전용)
```

---

## 📁 VS Code 공유 폴더 구조 (.vscode)

본 프로젝트는 VS Code / Antigravity IDE 환경을 사용하는 팀원들을 위해 `.vscode` 디렉터리에 핵심 설정과 확장 추천 목록을 커밋하여 완벽한 협업 환경을 보장합니다.

```text
naver-cross-ide-java-standards/
└── .vscode/
    ├── extensions.json      (✅ Commit: Checkstyle, SonarLint 등 프로젝트 필수/권장 확장 프로그램 목록)
    ├── settings.json        (✅ Commit: 포맷터 파일 경로, Checkstyle 룰셋 경로, 저장 시 자동 포맷팅 등 IDE 동작 설정)
    ├── rule-config/         (✅ Commit: 네이버 핵데이 컨벤션 설정 파일 모음 - VS Code 환경 적용용)
    ├── setup.sh             (✅ Commit: macOS / Linux용 권장 확장 프로그램 자동 설치 스크립트)
    └── setup.ps1            (✅ Commit: Windows용 권장 확장 프로그램 자동 설치 스크립트)
```
