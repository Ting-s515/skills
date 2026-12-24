# Python (Behave) Step Definitions 範例
#
# 框架：Behave（以下使用預設的 parse matcher）
# Scope：不支援，features/steps/ 下所有步驟全域共用，分檔不會隔離
# 命名：每個 Feature 的步驟放在獨立的 *_steps.py 檔案下，方便查找
#
# Why: 相同步驟文字只能定義一次，否則 AmbiguousStep 會讓所有 Feature 都無法執行，
#      所以新增前先搜尋既有步驟並沿用
# Syntax: 字串參數用 "{param}" 雙引號包覆，整數參數用 {param:d} 加型別後綴

from behave import given, when, then

# Given：建立前置狀態 / 準備測試資料
@given('用戶已註冊帳號 "{email}"')
def step_impl(context, email):
    pass  # 準備測試資料

@given('帳號未被鎖定')
def step_impl(context):
    pass  # 確認帳號狀態

# When：執行觸發動作（一個 Scenario 理想只有一個 When）
@when('用戶輸入正確的帳號密碼')
def step_impl(context):
    pass  # 執行登入

@when('用戶輸入錯誤的密碼')
def step_impl(context):
    pass  # 執行登入（密碼錯誤）

# Then：驗證預期結果
@then('系統導向至首頁')
def step_impl(context):
    pass  # 驗證頁面導向

@then('顯示錯誤訊息 "{message}"')
def step_impl(context, message):
    pass  # 驗證錯誤提示

@then('待發送清單應包含 {expected_count:d} 筆資料')
def step_impl(context, expected_count):
    pass  # 驗證筆數

# Scenario Outline 參數透過 Examples 傳入
@then('帳號狀態為 "{status}"')
def step_impl(context, status):
    pass  # 驗證帳號狀態


# --- Cucumber Expressions 寫法（Behave 1.3.0 以上，需自行啟用）---
#
# features/environment.py：
#   from behave.cucumber_expression import use_step_matcher_for_cucumber_expressions
#   use_step_matcher_for_cucumber_expressions()
#
# 步驟檔：{string} 已包含引號，不要再加雙引號
#   @given('用戶已註冊帳號 {string}')
#   def step_impl(context, email): ...
#
#   @then('待發送清單應包含 {int} 筆資料')
#   def step_impl(context, expected_count): ...
