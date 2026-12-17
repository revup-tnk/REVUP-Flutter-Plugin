# Revup에서 Reward Callback 수신하기

* 응답받을 Server는 [Revup Server Callback API](#revup-server-callback-api) 의 규격에 맞추어 생성합니다.
* 응답받을 Server의 URL은 Revup Admin Page에 **Callback을 등록합니다**. 외부 사용자는 Revup 담당자를 통해서 등록 해 주세요. (Admin에 등록되는 Server Callback의 형태는 *Revup Server Callback API* 문서의 Example를 참조해 주세요.)

<br/>

## Revup Server Callback API

| Methods      | GET                                                         |
|--------------|-------------------------------------------------------------|
| Content-Type | -                                                           |
| Accept       | -                                                           |
| URL Format   | http<span>s://m</span>y-server.com/anypath?{URL_PARAMETERS} |

* URL_PARAMETERS는 이하 [Revup Server Parameters](#revup-server-parameters) 를 참조합니다.
* Example
    * Placeholder(`[USER_ID]` 처럼 대괄호로 감싼 값)는 고정되어 있으며, 서버는 이 자리만 실제 값으로 치환합니다.
    * 파라미터 Key 이름(`userId`, `userID`, `uid` 등)은 자유롭게 정할 수 있으며, 등록한 URL에 적은 이름 그대로 전달됩니다. 아래 [Parameters](#revup-server-parameters) 표의 Name은 권장 이름입니다.
    * http<span>s://</span>my-server.com/anypath?transactionId=[TRANSACTION_ID]&signature=[SIGNATURE]&unitId=[UNIT_ID]&userId=[USER_ID]&adid=[ADID]&rewardUnit=[REWARD_UNIT]&rewardAmount=[REWARD_AMOUNT]&network=[NETWORK]&adname=[ADNAME]&shareAdType=[SHARE_ADTYPE]&customData=[CUSTOM_DATA]

<br/><br/>

## Revup Server Parameters

| Name          | Placeholder    | Description                      |
|---------------|----------------|----------------------------------|
| transactionId | TRANSACTION_ID | 고유한 ID값. 중복호출 여부에 사용 할 수 있다.     |
| signature     | SIGNATURE      | Callback 유효성 검증용 서명 값 (HMAC-MD5, 소문자 16진수 32자) |
| unitId        | UNIT_ID        | 참여한 광고 UnitID                    |
| userId        | USER_ID        | Client에서 setUserID로 설정한 UserID   |
| adid          | ADID           | 광고 추적 ID(iOS: IDFA)              |
| rewardUnit    | REWARD_UNIT    | 보상 화폐 단위                         |
| rewardAmount  | REWARD_AMOUNT  | 보상 지급 수량                         |
| network       | NETWORK        | 보상 지급 네트워크사                    |
| adname        | ADNAME         | 광고명                               |
| shareAdType   | SHARE_ADTYPE   | Offerwall or Sponsorship           |
| customData    | CUSTOM_DATA    | setRewardedCheckParam으로 설정 된 값  |

* signature는 Revup Admin Page에서 발급받은 **secretKey**를 키로 하는 **HMAC-MD5** 값입니다(단순 MD5 해시가 아닙니다). 외부 사용자는 Revup 담당자를 통해서 secretKey를 발급받아 사용합니다.
  * 대상 문자열: `userId + rewardUnit + rewardAmount + transactionId` — 네 값을 구분자 없이 순서대로 이어 붙입니다.
  * 결과값: 소문자 16진수 문자열(32자)
  * 검증하려면 Callback URL에 `[USER_ID]`, `[REWARD_UNIT]`, `[REWARD_AMOUNT]`, `[TRANSACTION_ID]`, `[SIGNATURE]`를 모두 포함해야 합니다.
  * 구현은 아래 [Sample Codes](#sample-codes)의 `getHMAC`, `makePlainText`를 참고해 주세요.

<br/><br/>


## 재시도 정책
HTTP Status code가 200이 아닌 경우(연결 실패·응답 시간 초과 포함), Revup server는 재시도 시간 기준에 따라 Application/Game Server의 callback URL을 지속적으로 재호출합니다.
<br></br>

Revup 내 재시도 시간의 간격은 다음과 같습니다.

| 시도 횟수 | 대기 시간      |
|-------|------------|
| 1회 차  | 10초 후 재시도  |
| 2회 차  | 1분 후 재시도   |
| 3회 차  | 10분 후 재시도  |
| 4회 차  | 30분 후 재시도  |
| 5회 차  | 1시간 후 재시도  |
| 6회 차  | 6시간 후 재시도  |
| 7회 차  | 6시간 후 재시도  |
| 8회 차  | 12시간 후 재시도 |
| 9회 차  | 12시간 후 재시도 |
| 10회 차 | 12시간 후 재시도 |

단, 재시도 횟수는 최대 10회이며, 초과할 경우 실패 로그를 DB에 저장하되 재시도 하지 않습니다.

재호출 시 transactionId는 처음 호출과 동일하므로, transactionId 기준으로 중복 지급을 막아 주세요.

<br/><br/>

## Sample Codes
```js
var express = require('express');
var crypto = require('crypto')
var secret = "YOUR_REWARDED_CALLBACK_SECRET_KEY";

app.listen(process.env.PORT || 3412);

app.get('/', function (req, res) {
    var userId = req.query.userId;
    var rewardUnit = req.query.rewardUnit;
    var rewardAmount = req.query.rewardAmount;
    var transactionId = req.query.transactionId;
    var signature = req.query.signature;
    var plainText = makePlainText(userId, rewardUnit, rewardAmount, transactionId);
    var hmac = getHMAC(plainText, secret);

    console.log(hmac);
    console.log(signature);

    // Signatures checking
    if (hmac === signature) {
        // Check for duplicated transaction id here (whether player already has received the reward)
        if (!isDuplicatedReward(transactionId)) {  
            // If there's no duplicate - give virtual goods to player
            // and store the transaction id for duplicate checking.
            giveReward(transactionId);

            // On success, return 200 and include 'OK' in the HTTP body
            res.status(200).send('OK');
        } else {       
            // reward already received by user
            res.status(200).send('DUPLICATED');
        }
    } else {
        // signature error
        res.status(200).send('SIGNATURE_ERROR');
    }
});

function getHMAC(plainText, secret) {
    return crypto.createHmac('md5', secret).update(plainText).digest('hex');
}

function makePlainText(userId, rewardUnit, rewardAmount, transactionId) {
    return userId.concat(rewardUnit, rewardAmount, transactionId);
}

function isDuplicatedReward(transactionId) {
    // check transaction id is duplicated or not  
    return false;
}

function giveReward(transactionId) {
    // give reward to user
    // store transaction id for future checking
}
```
