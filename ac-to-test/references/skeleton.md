# 各語言骨架差異

只讀取目標語言的段落。每個範例只示範一條 AC，其餘 AC 依相同結構重複；專案已使用其他測試框架時，沿用專案的框架與匯入方式。

## TypeScript

`describe`／`it` 為全域函式時不需匯入（Jest 預設）；Vitest 未開啟 `globals` 時要從 `vitest` 匯入 `describe`、`it`、`expect`。

```typescript
// coupon-apply.test.ts
// 此測試骨架由 AC-coupon-apply.md 自動產出
// 實作完成後，將 TODO 替換為實際呼叫與斷言

describe('coupon-apply', () => {

  // AC-001 Happy Path — 有效折價券正確折抵
  it('AC001_GivenValidCoupon_WhenApply_ShouldReturnCorrectDiscount', () => {
    // Given: 購物車小計為 1200 且折價券 SAVE100 有效
    // When: 使用者套用折價券
    // Then: 訂單應回傳折抵金額 100
    // And: 應付總額為 1100

    // TODO: import entry point 並實作以下斷言
    // const result = applyCoupon({ cartTotal: 1200, couponCode: 'SAVE100' })
    // expect(result.discountAmount).toBe(100)
    // expect(result.finalTotal).toBe(1100)

    expect(true).toBe(false) // 紅燈佔位，實作完成後移除此行
  })

})
```

## C#

xUnit，類別名稱為 `{FeatureName}Tests`；專案沒有全域 `using Xunit;` 時要自行加上。`Assert.Fail` 需 xUnit 2.5 以上，更舊的版本改用 `Assert.True(false, "...")`。

```csharp
using Xunit;

public class CouponApplyTests
{
    // AC-001 Happy Path — 有效折價券正確折抵
    [Fact]
    public void AC001_GivenValidCoupon_WhenApply_ShouldReturnCorrectDiscount()
    {
        // Given / When / Then / And 註解與 TODO 草稿
        // Assert.Equal(100, result.DiscountAmount);

        Assert.Fail("紅燈佔位，實作完成後移除此行");
    }
}
```

## Java

JUnit 5 + AssertJ，`@DisplayName` 與方法名相同；檔案開頭加上對應的 `package`。

```java
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.fail;

class CouponApplyTest {

    // AC-001 Happy Path — 有效折價券正確折抵
    @Test
    @DisplayName("AC001_GivenValidCoupon_WhenApply_ShouldReturnCorrectDiscount")
    void AC001_GivenValidCoupon_WhenApply_ShouldReturnCorrectDiscount() {
        // Given / When / Then / And 註解與 TODO 草稿
        // assertThat(result.getDiscountAmount()).isEqualTo(100);

        fail("紅燈佔位，實作完成後移除此行");
    }
}
```

## Python

pytest，測試放在 `Test{FeatureName}` 類別，方法名加 `test_` 前綴。

```python
import pytest


class TestCouponApply:

    # AC-001 Happy Path — 有效折價券正確折抵
    def test_AC001_GivenValidCoupon_WhenApply_ShouldReturnCorrectDiscount(self):
        # Given / When / Then / And 註解與 TODO 草稿
        # assert result.discount_amount == 100

        pytest.fail("紅燈佔位，實作完成後移除此行")
```

## Flutter/Dart

```dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CouponApply', () {
    // AC-001 Happy Path — 有效折價券正確折抵
    test('AC001_GivenValidCoupon_WhenApply_ShouldReturnCorrectDiscount', () {
      // Given / When / Then / And 註解與 TODO 草稿
      // expect(result.discountAmount, equals(100));

      fail('紅燈佔位，實作完成後移除此行');
    });
  });
}
```
