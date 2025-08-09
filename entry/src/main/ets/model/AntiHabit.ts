// entry/src/main/ets/model/AntiHabit.ts

// 使用 class 来定义我们的数据结构
export class AntiHabit {
  id: number;          // 唯一ID
  name: string;        // 习惯名称
  lastBreakDate: Date; // 上次破戒的日期

  constructor(id: number, name: string, lastBreakDate: Date) {
    this.id = id;
    this.name = name;
    this.lastBreakDate = lastBreakDate;
  }
}