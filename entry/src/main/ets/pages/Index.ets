// import { AntiHabit } from '../model/AntiHabit';
// import { calculateDaysBetween } from '../util/DateUtil';
// import { AddHabitDialog } from '../view/AddHabitDialog';
// import { habitStorage } from '../util/HabitStorage'; // 1. 导入我们的存储工具
// import common from '@ohos.app.ability.common'; // 导入获取上下文的模块
// import { achievementService } from '../util/AchievementService';
// import router from '@ohos.router';
// interface AchievementDialogParams {
//   names: string[];
// }
// @Entry
// @Component
// struct Index {
//   // 使用 @State 装饰器创建状态变量，用于存放习惯列表
//   // 当这个数组变化时，UI会自动更新
//   @State habits: AntiHabit[] = [
//     // new AntiHabit(1, '没喝奶茶', new Date('2024-05-20')),
//     // new AntiHabit(2, '没熬夜到1点', new Date('2024-05-25')),
//     // new AntiHabit(3, '没说脏话', new Date())
//   ];
//   // 用一个状态变量来记录将要被删除的习惯的索引。-1 代表没有要删除的
//   @State habitToDeleteIndex: number = -1;
//   // --- 成就系统相关状态和控制器 ---
//   @State newAchievementNames: string[] = [];
//   private context: common.UIAbilityContext | null = null; // 用于存储上下文
//   // 使用 @Builder 定义一个UI构建函数，用于创建弹窗内容
//   private deleteDialogController: CustomDialogController = new CustomDialogController({
//     builder: this.DeleteConfirmDialog, // 告诉控制器，弹窗长什么样由 DeleteConfirmDialog 这个 @Builder 决定
//     autoCancel: true // 点击弹窗外部可以关闭它
//   });
//   private achievementDialogController: CustomDialogController = new CustomDialogController({
//     builder: () => {
//       this.AchievementUnlockedDialog({ names: this.newAchievementNames })
//     },
//     autoCancel: true,
//     alignment: DialogAlignment.Center
//   })
//   @Builder
//   private buildAddHabitDialog() {
//     // 声明弹窗UI，并传入必要的参数
//     AddHabitDialog({
//       controller: this.dialogController,
//       onConfirm: (name: string) => {
//         this.addNewHabit(name);
//       }
//     })
//   }
//
//   // 创建 CustomDialogController，并将 builder 指向我们的 @Builder 方法
//   private dialogController: CustomDialogController = new CustomDialogController({
//     builder: this.buildAddHabitDialog, // 直接传递方法引用
//     autoCancel: true, // 点击弹窗外部可关闭
//     alignment: DialogAlignment.Center // 弹窗居中显示
//   });
//
//   // 3. 添加 onPageShow 生命周期方法
//   onPageShow() {
//     this.context = getContext(this) as common.UIAbilityContext;
//     habitStorage.loadHabits(this.context).then(loadedHabits => {
//       let anyChange = false;
//       let allNewNames: string[] = [];
//
//       loadedHabits.forEach(habit => {
//         const newlyUnlocked = achievementService.checkAndUnlock(habit);
//         if (newlyUnlocked.length > 0) {
//           anyChange = true;
//           allNewNames.push(...newlyUnlocked);
//         }
//       });
//
//       this.habits = loadedHabits;
//
//       if (anyChange) {
//         this.newAchievementNames = allNewNames;
//         this.achievementDialogController.open();
//         if (this.context) {
//           habitStorage.saveHabits(this.context, this.habits);
//         }
//       }
//     })
//   }
//
//
//   // --- 业务逻辑方法 ---
//   async resetHabit(index: number) {
//     if (!this.context) return;
//     const oldHabit = this.habits[index];
//     const updatedHabit = new AntiHabit(oldHabit.id, oldHabit.name, new Date(), []);
//     this.habits[index] = updatedHabit;
//     await habitStorage.saveHabits(this.context, this.habits);
//   }
//
//   async addNewHabit(name: string) {
//     if (!this.context) return;
//     const newId = new Date().getTime();
//     const newHabit = new AntiHabit(newId, name, new Date());
//     this.habits.unshift(newHabit);
//     await habitStorage.saveHabits(this.context, this.habits);
//   }
//
//   async deleteHabit(index: number) {
//     // 安全检查，防止索引越界等问题
//     if (!this.context || index < 0 || index >= this.habits.length) {
//       return;
//     }
//
//     // 核心操作：从 habits 数组中移除元素。
//     // a.splice(index, 1) 的意思是，从数组 a 的第 index 个位置开始，删除 1 个元素。
//     this.habits.splice(index, 1);
//
//     // 将修改后的数组重新保存到手机存储中，实现持久化
//     await habitStorage.saveHabits(this.context, this.habits);
//   }
//   // --- UI 构建 ---
//   @Builder AchievementUnlockedDialog(params: AchievementDialogParams) {
//     Column({ space: 20 }) {
//       Text('恭喜！')
//         .fontSize(24).fontWeight(FontWeight.Bold)
//       Text(`你解锁了新的成就：\n${params.names.join('、')}`)
//         .fontSize(18)
//         .textAlign(TextAlign.Center)
//         .lineHeight(24)
//       Button('太棒了！')
//         .width('80%')
//         .type(ButtonType.Capsule)
//         .onClick(() => {
//           this.achievementDialogController.close()
//         })
//     }.width('80%').padding(25).backgroundColor(Color.White).borderRadius(20)
//   }
//
//   // --- 删除确认 ---
//   @Builder DeleteConfirmDialog() {
//     // Column 是一个垂直布局容器，space: 20 表示里面的元素垂直间距为20
//     Column({ space: 20 }) {
//       Text('确认删除')
//         .fontSize(22).fontWeight(FontWeight.Bold)
//       Text('你确定要删除这个习惯吗？\n此操作不可撤销。')
//         .fontSize(16).textAlign(TextAlign.Center).fontColor(Color.Gray)
//
//       // Row 是一个水平布局容器
//       Row({ space: 15 }) {
//         Button('取消')
//           .layoutWeight(1) // layoutWeight(1) 表示它会和兄弟组件均分剩余空间
//           .onClick(() => {
//             this.deleteDialogController.close(); // 关闭对话框
//           })
//
//         Button('确认删除')
//           .layoutWeight(1)
//           .type(ButtonType.Capsule) // 胶囊形状的按钮
//           .backgroundColor('#ff7def41') // 红色，表示危险操作
//           .onClick(() => {
//             if (this.habitToDeleteIndex !== -1) {
//               this.deleteHabit(this.habitToDeleteIndex); // 调用真正的删除方法
//             }
//             this.deleteDialogController.close(); // 关闭对话框
//           })
//       }
//       .width('100%')
//     }
//     .width('80%') // 对话框宽度为屏幕的80%
//     .padding(25)
//     .backgroundColor(Color.White)
//     .borderRadius(20)
//   }
//
//   build() {
//     // Stack 布局用于实现悬浮按钮效果
//     Stack() {
//       // 主内容区
//       Column() {
//         // 大标题
//         Text('今天你“没做”什么？')
//           .fontSize(30)
//           .fontWeight(FontWeight.Bold)
//           // 【外层修改 2】给标题左右加上 padding，使其在 90% 的宽度内居中
//           .width('100%') // 确保 Text 撑满父 Column 的宽度
//           .textAlign(TextAlign.Center) // 文字内容居中
//           .padding({ top: 40, bottom: 20 }) // 增加顶部安全距离
//
//         // 习惯列表
//         List({ space: 12, initialIndex: 0 }) {
//           ForEach(this.habits, (habit: AntiHabit, index: number) => {
//             ListItem() {
//               // 用 Stack 包裹原来的 Column，来实现叠加效果
//               Stack() {
//               // 单个习惯卡片
//               Column() {
//                 // 上半部分：习惯名称和天数
//                 Row() {
//                   Text(habit.name)
//                     .fontSize(20)
//                     .layoutWeight(1) // 占据剩余空间
//
//                   Text(`${calculateDaysBetween(habit.lastBreakDate, new Date())} 天`)
//                     .fontSize(24)
//                     .fontWeight(FontWeight.Bold)
//                     .fontColor('#3cba54')
//                 }
//                 .width('100%')
//                 .padding({ top: 20, left: 20, right: 20, bottom: 15 })
//                 // 传递可序列化数据
//                 .onClick(() => {
//                   if (!this.context) return;
//                   const habitData = this.habits[index].toJSON(); // 实现对象的序列化方法
//                   this.getUIContext().getRouter().pushUrl({
//                     url: 'pages/AchievementPage',
//                     params: { habit: habitData }
//                   }, (err) => {
//                     if (err) console.error('跳转失败:', err);
//                   })
//                 })
//
//                 // 下半部分：重置按钮
//                 Button('我失败了...', { type: ButtonType.Capsule })
//                   .width('60%')
//                   .height(40)
//                   .backgroundColor('#fffa0a26')
//                   .fontColor(Color.White)
//                   .margin({ bottom: 15 })
//                   .onClick(() => {
//                     this.resetHabit(index);
//                   })
//               }
//               .width('100%')
//               .backgroundColor(Color.White)
//               .borderRadius(15)
//               .shadow({ radius: 6, color: '#1F000000', offsetX: 2, offsetY: 4 })
//               .alignItems(HorizontalAlign.Center)
//
//                 Image($r('app.media.ic_delete')) // 使用我们第一步添加的图标
//                   .width(28)
//                   .height(28)
//                   .fillColor(Color.Gray) // 可以给SVG图标设置颜色
//                   .padding(8) // 扩大点击区域
//                   .margin({ top: 0, right: 0 }) // 调整位置，让它离边角有一定距离
//                   .onClick(() => {
//                     // 点击按钮时，记录要删除的索引，并打开对话框
//                     this.habitToDeleteIndex = index;
//                     this.deleteDialogController.open();
//                   })
//                   .align(Alignment.TopEnd)
//                   .margin({ top: 7, right: 7 })
//
//               }
//               .width('100%')
//             }
//           })
//         }
//         .width('100%')
//         .layoutWeight(1) // 列表填满剩余垂直空间
//         .edgeEffect(EdgeEffect.Spring) // 列表滚动到边缘时有回弹效果
//       }
//       .width('90%')
//       .height('100%')
//
//
//       // 悬浮添加按钮
//       Button({ type: ButtonType.Circle }){
//         Image($r('app.media.built'))
//           .width(30)
//           .height(30)
//           .fillColor(Color.White)
//       }
//         .width(56)
//         .height(56)
//         .backgroundColor('#ffffffff')
//         .margin({ right: 30, bottom: 40 })
//         .shadow({ radius: 10, color: '#1F000000' })
//         .onClick(() => {
//         this.dialogController.open();
//       })
//       .align(Alignment.BottomEnd)
//     }
//     .width('100%')
//     .height('100%')
//     .backgroundColor('#F1F3F5')
//     .alignContent(Alignment.Center)
//   }
// }
import { AntiHabit } from '../model/AntiHabit';
import { calculateDaysBetween } from '../util/DateUtil';
import { AddHabitDialog } from '../view/AddHabitDialog';
import { habitStorage } from '../util/HabitStorage';
import common from '@ohos.app.ability.common';
import { achievementService } from '../util/AchievementService';
import router from '@ohos.router';

interface AchievementDialogParams {
  names: string[];
}

@Entry
@Component
struct Index {
  @State habits: AntiHabit[] = [];
  @State habitToDeleteIndex: number = -1;
  @State newAchievementNames: string[] = [];

  private context: common.UIAbilityContext | null = null;

  private deleteDialogController: CustomDialogController = new CustomDialogController({
    builder: this.DeleteConfirmDialog,
    autoCancel: true
  });

  private achievementDialogController: CustomDialogController = new CustomDialogController({
    builder: () => {
      this.AchievementUnlockedDialog({ names: this.newAchievementNames })
    },
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  @Builder
  private buildAddHabitDialog() {
    AddHabitDialog({
      controller: this.dialogController,
      onConfirm: (name: string) => {
        this.addNewHabit(name);
      }
    })
  }

  private dialogController: CustomDialogController = new CustomDialogController({
    builder: this.buildAddHabitDialog,
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  onPageShow() {
    this.context = getContext(this) as common.UIAbilityContext;
    habitStorage.loadHabits(this.context).then(loadedHabits => {
      let anyChange = false;
      let allNewNames: string[] = [];

      loadedHabits.forEach(habit => {
        const newlyUnlocked = achievementService.checkAndUnlock(habit);
        if (newlyUnlocked.length > 0) {
          anyChange = true;
          allNewNames.push(...newlyUnlocked);
        }
      });

      this.habits = loadedHabits;

      if (anyChange) {
        this.newAchievementNames = allNewNames;
        this.achievementDialogController.open();
        if (this.context) {
          habitStorage.saveHabits(this.context, this.habits);
        }
      }
    })
  }

  async resetHabit(index: number) {
    if (!this.context) return;
    const oldHabit = this.habits[index];
    const updatedHabit = new AntiHabit(oldHabit.id, oldHabit.name, new Date(), []);
    this.habits[index] = updatedHabit;
    await habitStorage.saveHabits(this.context, this.habits);
  }

  async addNewHabit(name: string) {
    if (!this.context) return;
    const newId = new Date().getTime();
    const newHabit = new AntiHabit(newId, name, new Date());
    this.habits.unshift(newHabit);
    await habitStorage.saveHabits(this.context, this.habits);
  }

  async deleteHabit(index: number) {
    if (!this.context || index < 0 || index >= this.habits.length) {
      return;
    }
    this.habits.splice(index, 1);
    await habitStorage.saveHabits(this.context, this.habits);
  }

  @Builder AchievementUnlockedDialog(params: AchievementDialogParams) {
    Column({ space: 20 }) {
      Text('恭喜！')
        .fontSize(24).fontWeight(FontWeight.Bold)
      Text(`你解锁了新的成就：\n${params.names.join('、')}`)
        .fontSize(18)
        .textAlign(TextAlign.Center)
        .lineHeight(24)
      Button('太棒了！')
        .width('80%')
        .type(ButtonType.Capsule)
        .onClick(() => {
          this.achievementDialogController.close()
        })
    }.width('80%').padding(25).backgroundColor(Color.White).borderRadius(20)
  }

  @Builder DeleteConfirmDialog() {
    Column({ space: 20 }) {
      Text('确认删除')
        .fontSize(22).fontWeight(FontWeight.Bold)
      Text('你确定要删除这个习惯吗？\n此操作不可撤销。')
        .fontSize(16).textAlign(TextAlign.Center).fontColor(Color.Gray)
      Row({ space: 15 }) {
        Button('取消')
          .layoutWeight(1)
          .onClick(() => {
            this.deleteDialogController.close();
          })
        Button('确认删除')
          .layoutWeight(1)
          .type(ButtonType.Capsule)
          .backgroundColor('#ff4d4f')
          .onClick(() => {
            if (this.habitToDeleteIndex !== -1) {
              this.deleteHabit(this.habitToDeleteIndex);
            }
            this.deleteDialogController.close();
          })
      }
      .width('100%')
    }
    .width('80%')
    .padding(25)
    .backgroundColor(Color.White)
    .borderRadius(20)
  }

  build() {
    Stack({alignContent: Alignment.BottomEnd}) {
      // 悬浮添加按钮固定到页面右下角
      Button({ type: ButtonType.ROUNDED_RECTANGLE }) {
        Image($r('app.media.built'))
          .width(30)
          .height(30)
          .fillColor(Color.White)

      }
      .width(56)
      .height(56)
      .backgroundColor('#ffffffff')
      .shadow({ radius: 10, color: '#1F000000' })
      .onClick(() => {
        this.dialogController.open();
      })
      .zIndex(999) // 确保按钮层级高于滚动内容
      .align(Alignment.Center) // 关键：固定到右下角
      .margin({ right: '5%', bottom: '5%' }) // 离边框 20px

      Column() {
        Text('今天你“没做”什么？')
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 40, bottom: 20 })

        List({ space: 12, initialIndex: 0 }) {
          ForEach(this.habits, (habit: AntiHabit, index: number) => {
            ListItem() {
              Stack({alignContent: Alignment.BottomEnd}) {
                // 白色卡片内容
                Column() {
                  Row() {
                    Text(habit.name)
                      .fontSize(20)
                      .layoutWeight(1)
                    Text(`${calculateDaysBetween(habit.lastBreakDate, new Date())} 天`)
                      .fontSize(24)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#3cba54')
                  }
                  .width('100%')
                  .padding({ top: 20, left: 20, right: 20, bottom: 15 })
                  .onClick(() => {
                    if (!this.context) return;
                    const habitData = this.habits[index].toJSON();
                    this.getUIContext().getRouter().pushUrl({
                      url: 'pages/AchievementPage',
                      params: { habit: habitData }
                    }, (err) => {
                      if (err) console.error('跳转失败:', err);
                    })
                  })

                  Button('我失败了...', { type: ButtonType.Capsule })
                    .width('60%')
                    .height(40)
                    .backgroundColor('#ffef4e4e')
                    .fontColor(Color.White)
                    .margin({ bottom: 15 })
                    .onClick(() => {
                      this.resetHabit(index);
                    })
                }
                .width('100%')
                .backgroundColor(Color.White)
                .borderRadius(15)
                .shadow({ radius: 6, color: '#1F000000', offsetX: 2, offsetY: 4 })
                .alignItems(HorizontalAlign.Center)

                // 删除按钮固定在卡片右上角
                Image($r('app.media.ic_delete'))
                  .width(28)
                  .height(28)
                  .fillColor(Color.Gray)
                  .padding(8)
                  .onClick(() => {
                    this.habitToDeleteIndex = index;
                    this.deleteDialogController.open();
                  })
                  .align(Alignment.Top) // 关键：对齐到右上角
                  .margin({ top: 7, right: 7 })
              }
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .height('100%')



    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')


    }
}
