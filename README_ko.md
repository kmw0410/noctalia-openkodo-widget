[Korean](README_ko.md) | [English](README.md)

# Noctalia용 OpenKodo 사용량 위젯

OpenKodo 구독 사용량을 표시하는 독립적인 Noctalia 바 위젯입니다. 바를 클릭하면 5시간, 7일, 월간 사용률과 초기화 시각을 볼 수 있습니다. 시각은 UTC이며 백분율은 금액이 아닌 사용률입니다.

## 요구 사항

- 플러그인 API 42 이상을 지원하는 Noctalia
- OpenKodo 콘솔에서 발급한 API 키
- 잠금 해제된 GNOME Keyring 또는 KWallet 등 Secret Service 저장소와 `secret-tool`(libsecret). 또는 KWallet과 `kwallet-query`

## 설치

저장소를 클론한 후 저장소 디렉터리에서 다음 명령을 실행하세요.

```sh
mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}/noctalia/plugins/openkodo"
cp -r plugin.toml *.luau *.svg translations "${XDG_DATA_HOME:-$HOME/.local/share}/noctalia/plugins/openkodo/"
noctalia msg plugins enable kmw/openkodo
```

Noctalia 설정에서 바에 `kmw/openkodo:bar`를 추가하세요. 바 위젯을 클릭하면 상세 패널이 열립니다. 바 위젯 설정에서 **바에 7일 사용률 표시**와 **바에 월간 사용률 표시**를 켜면 5시간 사용률과 함께 표시됩니다. 두 옵션은 기본적으로 꺼져 있습니다. 한국어와 영어 표시는 Noctalia의 언어 설정을 따릅니다.

## API 키 설정

플러그인은 API 키를 설정 파일이나 일반 파일에 저장하지 않습니다. 다음 중 저장소 하나를 선택하고 요청 시 잠금을 해제하세요. 실행 파일을 Noctalia 프로세스에서 찾을 수 없다면 플러그인 설정에 전체 경로를 지정할 수 있습니다.

### Secret Service: GNOME Keyring 또는 KWallet

기본 방식입니다. KDE에서는 KDE Wallet 설정에서 **Secret Service 인터페이스에 KWallet 사용**을 활성화하세요. 원하는 Secret Service 저장소를 실행하고 잠금을 해제한 다음 아래 명령을 실행합니다. Secret Service 버스 이름은 한 번에 한 저장소만 사용할 수 있습니다.

```sh
secret-tool store --label='OpenKodo API key' service noctalia-openkodo account api-key
```

터미널의 `Password:`에는 **OpenKodo API 키 전체**를 붙여넣고 Enter를 누르세요. 입력 내용은 표시되지 않습니다. 별도의 키링 생성 또는 잠금 해제 창이 나타나면 그 창에는 **키링 암호**를 입력하세요. 두 값은 서로 다릅니다. 키를 변경할 때도 같은 명령을 사용하면 됩니다.

### KWallet 직접 사용

KWallet의 Secret Service 인터페이스를 사용하지 않는다면 플러그인 설정의 **인증 정보 저장소**에서 **KWallet (직접 사용)**을 선택하세요. 기본 지갑 이름은 `kdewallet`이며 다르면 **KWallet 이름** 설정을 변경합니다. KWalletManager에서 폴더 `Passwords`, 항목 `noctalia-openkodo-api-key`에 암호 항목을 만들거나 bash 또는 zsh에서 다음 명령을 실행하세요.

```sh
read -rs OPENKODO_KEY
printf '%s' "$OPENKODO_KEY" | kwallet-query -f Passwords -w noctalia-openkodo-api-key kdewallet
unset OPENKODO_KEY
```

`read` 실행 후 API 키 전체를 붙여넣고 Enter를 누르세요. 프롬프트와 입력 문자는 표시되지 않습니다. 지갑 이름이 다르면 `kdewallet`을 바꾸세요. 요청하면 지갑 잠금을 해제하세요. 기존 항목은 덮어씁니다. API 키를 명령행이나 셸 기록에 직접 입력하지 마세요.

기본 갱신 주기는 60초이며 최소 30초까지 설정할 수 있습니다. 키를 변경한 뒤 다음 갱신을 기다리거나 아래 명령을 실행하세요.

```sh
noctalia msg plugin kmw/openkodo:usage all refresh
```

플러그인은 선택한 키링에서 키를 가져와 HTTPS 요청에 사용하며, 프로세스 인자·플러그인 설정·위젯 공유 상태에 키를 넣지 않습니다. 키링 잠금, 키 누락, 인증 실패 및 네트워크 오류는 위젯에 표시됩니다.

<sub>동봉된 로고와 공식 벡터 워드마크는 OpenKodo의 자산이며 해당 상표는 OpenKodo에 속합니다. 이 프로젝트는 독립적으로 제작되었으며 공식 후원을 의미하지 않습니다. [OpenKodo 브랜드 가이드](https://openkodo.ai/brand)와 [API 문서](https://openkodo.ai/docs/api)를 참고하세요. 플러그인 코드는 MIT 라이선스이며 브랜드 자산에는 OpenKodo의 별도 조건이 적용됩니다.</sub>
