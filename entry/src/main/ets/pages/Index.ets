@Entry
@Component
struct Index {
  @State habitName: string = '';
  @State lastFailureDate: string = '';

  aboutToAppear() {
    if (!this.lastFailureDate) {
      this.lastFailureDate = this.getTodayDateString();
    }
  }

  private getTodayDateString(): string {
    const now: Date = new Date();
    const y: number = now.getFullYear();
    const m: number = now.getMonth() + 1;
    const d: number = now.getDate();
    const pad = (n: number): string => (n < 10 ? '0' + n : '' + n);
    return `${y}-${pad(m)}-${pad(d)}`;
  }

  private calculateStreakDays(): number {
    if (!this.lastFailureDate) {
      return 0;
    }
    const dateParts = this.lastFailureDate.split('-').map(s => Number(s));
    const fy = dateParts[0];
    const fm = dateParts[1];
    const fd = dateParts[2];
    const failureDate: Date = new Date(fy, fm - 1, fd);


    const now: Date = new Date();
    const today: Date = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    const diffMs: number = today.getTime() - failureDate.getTime();
    const dayMs: number = 24 * 60 * 60 * 1000;
    const days: number = Math.floor(diffMs / dayMs);
    return days < 0 ? 0 : days;
  }

  private resetTodayFailed() {
    this.lastFailureDate = this.getTodayDateString();
  }

  build() {
    Column() {
      Text('反习惯追踪器')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 16 })

      // 输入要戒掉的习惯（直接双向绑定，不需要保存按钮）
      TextInput({ placeholder: '例如：喝奶茶 / 熬夜到1点', text: this.habitName })
        .onChange((v: string) => this.habitName = v)
        .width('90%')
        .margin({ bottom: 20 })

      // 连续天数显示
      Text('你已连续')
        .fontSize(16)
        .opacity(0.9)
      Text(this.calculateStreakDays().toString())
        .fontSize(64)
        .fontWeight(FontWeight.Bolder)
        .margin({ top: 6, bottom: 6 })
      Text(`天没 ${this.habitName ? this.habitName : '…'}`)
        .fontSize(16)
        .opacity(0.9)
        .margin({ bottom: 20 })

      // 重置按钮：表示今天破功，从今天重新开始计算
      Button('今天破功了（重置）')
        .type(ButtonType.Capsule)
        .onClick(() => this.resetTodayFailed())

      // 辅助信息
      Text(`上次失败：${this.lastFailureDate}`)
        .fontSize(14)
        .opacity(0.6)
        .margin({ top: 16 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(24)
  }
}