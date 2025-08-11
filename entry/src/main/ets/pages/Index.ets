import { AntiHabit } from '../model/AntiHabit';
import { calculateDaysBetween } from '../util/DateUtil';
import { AddHabitDialog } from '../view/AddHabitDialog';
import { habitStorage } from '../util/HabitStorage'; // 1. 导入我们的存储工具
import common from '@ohos.app.ability.common'; // 导入获取上下文的模块
import { achievementService } from '../util/AchievementService';
import router from '@ohos.router';
import { Achievement } from '../model/Achievement';
import { ALL_ACHIEVEMENTS } from '../util/AchievementList';
interface AchievementDialogParams {
  names: string[];
}
@Entry
@Component
struct Index {
  // 使用 @State 装饰器创建状态变量，用于存放习惯列表
  // 当这个数组变化时，UI会自动更新
  @State habits: AntiHabit[] = [
    // new AntiHabit(1, '没喝奶茶', new Date('2024-05-20')),
    // new AntiHabit(2, '没熬夜到1点', new Date('2024-05-25')),
    // new AntiHabit(3, '没说脏话', new Date())
  ];

  private context: common.UIAbilityContext | null = null; // 用于存储上下文
  // 使用 @Builder 定义一个UI构建函数，用于创建弹窗内容

  // --- 成就系统相关状态和控制器 ---
  @State newAchievementNames: string[] = [];
  private achievementDialogController: CustomDialogController = new CustomDialogController({
    builder: () => {
      this.AchievementUnlockedDialog({ names: this.newAchievementNames })
    },
    autoCancel: true,
    alignment: DialogAlignment.Center
  })
  @Builder
  private buildAddHabitDialog() {
    // 声明弹窗UI，并传入必要的参数
    AddHabitDialog({
      controller: this.dialogController,
      onConfirm: (name: string) => {
        this.addNewHabit(name);
      }
    })
  }

  // 创建 CustomDialogController，并将 builder 指向我们的 @Builder 方法
  private dialogController: CustomDialogController = new CustomDialogController({
    builder: this.buildAddHabitDialog, // 直接传递方法引用
    autoCancel: true, // 点击弹窗外部可关闭
    alignment: DialogAlignment.Center // 弹窗居中显示
  });

  // 3. 添加 onPageShow 生命周期方法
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


  // --- 业务逻辑方法 ---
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

  // --- UI 构建 ---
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

  build() {
    // Stack 布局用于实现悬浮按钮效果
    Stack({ alignContent: Alignment.BottomEnd }) {
      // 主内容区
      Column() {
        // 大标题
        Text('今天你“没做”什么？')
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .padding({ top: 40, bottom: 20 }) // 增加顶部安全距离

        // 习惯列表
        List({ space: 12, initialIndex: 0 }) {
          ForEach(this.habits, (habit: AntiHabit, index: number) => {
            ListItem() {
              // 单个习惯卡片
              Column() {
                // 上半部分：习惯名称和天数
                Row() {
                  Text(habit.name)
                    .fontSize(20)
                    .layoutWeight(1) // 占据剩余空间

                  Text(`${calculateDaysBetween(habit.lastBreakDate, new Date())} 天`)
                    .fontSize(24)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#3cba54')
                }
                .width('100%')
                .padding({ top: 20, left: 20, right: 20, bottom: 15 })
                // 传递可序列化数据
                .onClick(() => {
                  if (!this.context) return;
                  const habitData = this.habits[index].toJSON(); // 实现对象的序列化方法
                  this.getUIContext().getRouter().pushUrl({
                    url: 'pages/AchievementPage',
                    params: { habit: habitData }
                  }, (err) => {
                    if (err) console.error('跳转失败:', err);
                  })
                })

                // 下半部分：重置按钮
                Button('我失败了...', { type: ButtonType.Capsule })
                  .width('60%')
                  .height(40)
                  .backgroundColor('#ff4d4f')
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
            }
          })
        }
        .width('100%')
        .layoutWeight(1) // 列表填满剩余垂直空间
        .edgeEffect(EdgeEffect.Spring) // 列表滚动到边缘时有回弹效果
      }
      .width('90%')
      .height('100%')

      // 悬浮添加按钮
      Button({ type: ButtonType.Circle }){
        Image($r('app.media.built'))
          .width(30)
          .height(30)
          .fillColor(Color.White)
      }
        .width(56)
        .height(56)
        .backgroundColor('#ffffffff')
        .margin({ right: 30, bottom: 40 })
        .shadow({ radius: 10, color: '#1F000000' })
        .onClick(() => {
        this.dialogController.open();
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }
}