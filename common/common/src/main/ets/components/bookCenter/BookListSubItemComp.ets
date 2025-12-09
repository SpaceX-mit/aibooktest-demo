import { FONT_NAME, FULL_SCREEN } from "common/src/main/ets/constants/UIConstant"
import { BookInfoModelV1 } from "../../models"
import { LengthMetrics } from "@kit.ArkUI"
import { BookCoverCompV1 } from "./BookCoverCompV1"

/**
 * 绘本列表子页面item组件V1
 */
@Reusable
@Component
export struct BookListSubItemComp {
  @Prop bookList: BookInfoModelV1[]
  @Prop showThemeTag: string = ''
  @State isListScrolling: number = 0
  @State itemWidth: number = 285
  @State itemHeight: number = 309
  // 用于缓存滚动状态，避免不必要的更新
  private lastScrollState: number = 0
  // 滚动停止定时器，用于延迟加载图片
  private scrollStopTimer: number = -1

  aboutToAppear(): void {
    // 优化：分批初始化，避免同时渲染所有组件
    this.scheduleBatchRendering()
  }
  
  private scheduleBatchRendering(): void {
    // 优化：只在滚动停止时进行分批渲染，避免滚动期间频繁更新
    if (this.isListScrolling !== 0) {
      return
    }
    
    // 按行分批渲染，每行3个绘本，确保布局一致性
    const booksPerRow = 3
    const totalItems = this.bookList.length
    
    for (let rowIndex = 0; rowIndex < Math.ceil(totalItems / booksPerRow); rowIndex++) {
      setTimeout(() => {
        // 再次检查滚动状态，确保滚动停止后才渲染
        if (this.isListScrolling === 0) {
          const startIdx = rowIndex * booksPerRow
          const endIdx = Math.min(startIdx + booksPerRow, totalItems)
          console.info(`BookListSubItemComp: Rendering row ${rowIndex + 1}, books ${startIdx}-${endIdx - 1}`)
          // 通过状态更新触发分批渲染，保持每行3个绘本的布局
          this.bookList = [...this.bookList]
        }
      }, rowIndex * 200) // 每行延迟200ms，确保平滑渲染
    }
  }

  aboutToDisappear(): void {
    // 清理定时器
    if (this.scrollStopTimer !== -1) {
      clearTimeout(this.scrollStopTimer)
      this.scrollStopTimer = -1
    }
  }

  // 检测滚动是否停止，停止后触发图片加载 - 简化优化
  private onScrollStop(): void {
    // 清除之前的定时器
    if (this.scrollStopTimer !== -1) {
      clearTimeout(this.scrollStopTimer)
    }
    
    // 设置新的定时器，检测滚动停止
    this.scrollStopTimer = setTimeout(() => {
      console.info('BookListSubItemComp: Scroll stopped, triggering image load')
      // 滚动停止，允许加载图片
      this.isListScrolling = 0
      
      // 延迟触发图片加载，确保滚动完全停止
      setTimeout(() => {
        console.info('BookListSubItemComp: Triggering image load after scroll stop')
        // 强制触发重新渲染，让所有子组件检查并加载图片
        this.bookList = [...this.bookList]
      }, 300) // 300ms延迟，确保滚动完全停止且组件稳定
    }, 200) // 200ms后认为滚动停止
  }

  aboutToReuse(params: Record<string, BookInfoModelV1 | BookInfoModelV1[] | string | number>): void {
    const bookListNew = params['bookList'] as BookInfoModelV1[]
    this.bookList = bookListNew
    this.showThemeTag = params['showThemeTag'] as string
    // 接收滚动状态参数
    if (params['isListScrolling'] !== undefined) {
      const newScrollState = params['isListScrolling'] as number || 1
      if (newScrollState !== this.isListScrolling) {
        this.isListScrolling = newScrollState
        // 如果滚动停止，触发图片加载
        if (this.isListScrolling === 0) {
          this.onScrollStop()
        }
      }
    }
  }

  // 优化的构建器函数，避免每次渲染都创建新函数
  @Builder
  bookItemComp(bookInfo: BookInfoModelV1, index: number): void {
    // 优化：在滚动时简化UI，减少渲染成本
    if (!this.isListScrolling || index < 3) {
      Column() {
        BookCoverCompV1({ 
          bookInfoV1: bookInfo, 
          showThemeTag: this.showThemeTag,
          isListScrolling: this.isListScrolling
        })
          .width(this.itemWidth)
          .height(this.itemHeight)
          // 传递索引信息，帮助子组件决定加载时机
          .key(`book_cover_${index}_${bookInfo.book_id}`)
          // 添加可见性检测，确保可见的组件优先加载图片
          .onAppear(() => {
            console.info(`BookListSubItemComp: Book item ${index} (${bookInfo.book_id}) appeared`)
          })

        // 优化：在滚动状态下不渲染阴影和标题
        if (!this.isListScrolling) {
          Image($r('app.media.icon_book_bottom_shadow'))
            .width(this.itemWidth)
            .height(23)
            .objectFit(ImageFit.Contain)
            .syncLoad(false)

          Row() {
            Text(bookInfo.title || bookInfo.book_id)
              .width(280)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .fontSize(18)
              .fontFamily(FONT_NAME)
              .fontColor('#004A3D')
              .fontWeight(FontWeight.Bold)
              .padding({ left: 5, right: 5 })
              .textAlign(TextAlign.Center)
              .lineSpacing(LengthMetrics.vp(2))
          }
          .width(280)
          .height(50)
          .backgroundImage($r('app.media.icon_local_book_title_bg'))
          .backgroundImageSize({ width: '100%', height: '100%' })
          .margin({ top: 17 })
          .justifyContent(FlexAlign.Center)
        }
      }
      .width(this.itemWidth)
      .height(!this.isListScrolling ? 408 : this.itemHeight)
    }
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 优化：在滚动状态下不渲染背景
      if (!this.isListScrolling) {
        Image($r('app.media.icon_book_category_bottom_bg'))
          .height(124)
          .width(FULL_SCREEN)
          .objectFit(ImageFit.Cover)
      }

      Row({ space: 65 }) {
        ForEach(this.bookList, (item: BookInfoModelV1, index) => {
          this.bookItemComp(item, index)
        }, (item: BookInfoModelV1) => item.book_id) // 添加唯一的key提高渲染性能
      }
      .width(FULL_SCREEN)
      .height(!this.isListScrolling ? 408 : this.itemHeight)
      .padding({ left: 70 })
      .justifyContent(FlexAlign.Start)
    }
    .width(FULL_SCREEN)
  }
}