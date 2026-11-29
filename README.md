# Yonghun Kim · Robotics Portfolio

GitHub Pages / Jekyll 기반 개인 포트폴리오입니다. 별도 JavaScript 프레임워크나 빌드 도구 없이 HTML과 CSS를 수정합니다.

## 수정할 파일 찾기

| 바꾸려는 부분 | 파일 |
| --- | --- |
| 페이지 제목, 검색 설명, 섹션 표시 순서 | `index.html` |
| 상단 이름과 메뉴 | `_includes/header.html` |
| 이름, 소개, 프로필 사진, CV·외부 링크 | `_includes/sections/home.html` |
| 연구 관심사 | `_includes/sections/research.html` |
| 경력, 학력, 기술 목록 | `_includes/sections/experience.html` |
| 프로젝트 순서, 관제·제어 브릿지·경로 계획 프로젝트 | `_includes/sections/projects.html` |
| 휴머노이드 수어 인식·대화 | `_includes/projects/sign-language.html` |
| 양팔 휴머노이드 물체 조작 | `_includes/projects/manipulation.html` |
| 원격조작 | `_includes/projects/teleoperation.html` |
| 제스처 인식 | `_includes/projects/gesture.html` |
| 캐릭터 로봇 | `_includes/projects/character.html` |
| 성적, 논문, 수상, 활동, 어학 | `_includes/sections/academic.html` |
| 하단 문구 | `_includes/footer.html` |
| 배경·글자·포인트 색상, 글꼴, 공통 버튼 | `assets/css/base.css` |
| 섹션별 배치와 여백 | `assets/css/sections.css` |
| 모바일·태블릿 화면 | `assets/css/responsive.css` |
| 동영상 동시 재생 방지, GIF 불러오기, 연도 | `assets/app.js` |

`assets/style.css`는 위 CSS 세 파일을 순서대로 불러오는 진입점입니다. 색상은 `base.css` 맨 위의 `:root` 변수에서 바꿀 수 있습니다.

## 프로젝트 추가하기

1. `_includes/projects/`에서 비슷한 프로젝트 파일을 복사합니다.
2. 새 파일의 `id`, 제목, 설명, 영상 경로를 수정합니다. `id`는 페이지 안에서 중복되지 않아야 합니다.
3. `_includes/sections/projects.html`의 원하는 위치에 `{% include projects/새파일.html %}`을 추가합니다.

이미지는 `images/`, 영상은 `videos/`, CV는 `reference/`에 보관합니다. include 파일 안에서도 경로는 `index.html`을 기준으로 작성합니다. 동영상은 사용자가 재생할 때 로드하며, 대용량 GIF는 버튼을 클릭할 때만 불러옵니다.

## 로컬 확인

### 처음 한 번: 환경 준비 (Ubuntu/Debian)

프로젝트 폴더에서 `setup_local.sh`를 실행하면 필요한 패키지와 gem을 한 번에 설치합니다.

```sh
chmod +x setup_local.sh   # 최초 1회
./setup_local.sh          # 설치만
./setup_local.sh --serve  # 설치 후 바로 로컬 서버 실행
```

스크립트가 하는 일:

1. `ruby-full`, `ruby-dev`, `ruby-bundler`, `build-essential`, `zlib1g-dev` 중 없는 패키지를 apt로 설치합니다. 이 단계에서 sudo 암호를 묻습니다.
2. gem을 프로젝트의 `vendor/bundle`에 설치합니다(`bundle install`, sudo 불필요).
3. `--serve`를 붙이면 `bundle exec jekyll serve`를 실행합니다. `--serve` 뒤의 옵션은 그대로 jekyll에 전달됩니다.

### 이후: 로컬 서버 실행

```sh
bundle exec jekyll serve
# 또는
./setup_local.sh --serve
```

브라우저에서 `http://localhost:4000`을 엽니다. 파일을 저장하면 자동으로 다시 빌드되므로 새로고침만 하면 됩니다.

### 문제 해결

| 증상 | 해결 |
| --- | --- |
| `mkmf.rb can't find header files for ruby` | `ruby-dev`가 없습니다. `./setup_local.sh`를 다시 실행하거나 `sudo apt install ruby-dev` |
| `bundler: command not found: jekyll` | `bundle install`이 끝까지 완료되지 않았습니다. 위 오류를 먼저 해결한 뒤 다시 실행 |
| `Address already in use ... 127.0.0.1:4000` | 4000번 포트를 다른 프로그램이 사용 중입니다. `./setup_local.sh --serve --port 4001`로 실행하고 `http://localhost:4001`을 엽니다. 점유 프로세스 확인: `sudo lsof -i :4000` |
| `vendor/bundle/.../welcome-to-jekyll.markdown.erb` 날짜 오류 | `_config.yml`의 `exclude`에 `vendor`가 빠졌습니다. 다시 추가합니다 |
| `To use retry middleware ... faraday-retry` | 경고일 뿐이므로 무시해도 됩니다 |

`_config.yml`에 `exclude`를 직접 지정하면 Jekyll 기본 제외 목록이 대체되므로, `vendor`, `.bundle`, `setup_local.sh` 항목은 지우지 않아야 합니다.

### 참고 Jekyll이 include를 조합하므로 `index.html` 파일을 직접 열거나 일반 정적 서버만 실행하면 전체 화면이 표시되지 않습니다. GitHub Pages에서는 기존 Jekyll 설정으로 조합됩니다. 저장소의 Pages 배포 방식이 GitHub Actions라면 해당 워크플로에서 Jekyll 빌드를 실행해야 합니다.
