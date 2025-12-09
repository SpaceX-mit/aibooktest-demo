
export enum BookDownloadState{
  NO_DOWNLOAD = 0,
  DOWNLOADED = 1,
  DOWNLOAD_FAIL = 2,
  DOWNLOADING = 3
}

export enum BookType {
  COMMON = 'common',
  DYNAMIC = 'dynamic'
}

/**
 * 绘本信息
 */
@ObservedV2
export class BookInfoModel {
  book_id: string = ''
  @Trace title: string = ''
  @Trace status: string = '' // 对应枚举类 BookStatus
  story: string = ''
  @Trace create_time: string = '' //创建时间
  update_time: string = '' //更新时间

  themes: string = ''
  @Trace themesKeys: string[] = [] // 这个属性的内容取自  themes 的 key

  country:string = ''
  lang:string = ''
  @Trace cover: string = '' //封面
  age_range:string = ''
  type:string = ''  //绘本类型 dynamic - 动态绘本 ; common - 普通绘本
  isExactMatch: boolean = false //是否精准匹配 用于绘本搜索排序

  background_music: string = ''
  characters: BookCharacterModel[] = []
  @Trace scenes: BookSceneModel[] = []
  questions: BookQuestionModel[] = []
  idempotency_key: string = ''

  @Trace downloaded: number = 0 // 0: 非本地绘本  1：本地绘本  2：当次下载失败 3:下载中
  downloadedTime:number = 0 // 下载完成的时间
  @Trace generateProgress: number = 0 // 绘本生成进度（本地模拟 0-100）
  @Trace downloadProgress: number = 0 // 绘本资源下载进度（本地模拟 0-100）
  downloadNum: number = 0 // 需要下载的资源总数（用于计算下载速度用）
  @Trace readCount: number = 0 //本地阅读频率
  @Trace isSelected: boolean = false //是否被选中
  @Trace bookDownloadCount:number = 0 //绘本被下载数量

  isPreset:number = 0 // 是否为预置的绘本

  summary: string = '' // 故事概要
  moral: string = ''// 教育意义/道德描述
  keywords: string[] = []
  emotions: string[] = []
}

export class BookCharacterModel {
  features: string = ''
  name: string = ''

  constructor(initializer?: Partial<BookCharacterModel>) {
    if (initializer) {
      this.features = initializer.features ?? this.features;
      this.name = initializer.name ?? this.name;
    }
  }
}

@ObservedV2
export class BookSceneModel {
  scene_id: string = ''
  book_id: string = ''
  page_number: number = 0
  content:string = ''
  content_audio: string = ''
  description: string = ''
  sound_effect: string = ''
  summary: string = ''
  @Trace illustration: string = '' // 插图
  @Trace video: string = ''
  characters: BookCharacterModel[] = []
  resoure_in_hap: boolean = true
  @Trace status: string = ''
  first_history_id: string = ''
  @Trace current_history_id: string = ''

  constructor(initializer?: Partial<BookSceneModel>) {
    if (initializer) {
      // Object.assign(this, initializer);
      this.book_id = initializer.book_id ?? this.book_id;
      this.scene_id = initializer.scene_id ?? this.scene_id;
      this.page_number = initializer.page_number ?? this.page_number;
      this.description = initializer.description ?? this.description;
      this.summary = initializer.summary ?? this.summary;
      this.content = initializer.content ?? this.content;
      this.illustration = initializer.illustration ?? this.illustration;
      this.video = initializer.video ?? this.video;
      this.content_audio = initializer.content_audio ?? this.content_audio;
      this.resoure_in_hap = initializer.resoure_in_hap ?? this.resoure_in_hap;
      this.status = initializer.status ?? this.status;
      this.first_history_id = initializer.first_history_id ?? this.first_history_id;
      this.current_history_id = initializer.current_history_id ?? this.current_history_id;
    }
  }
}

export class BookQuestionModel {
  id: number = 0
  question: string = ''
  question_audio: string = ''
  options: string[] = []
  options_audio: string[] = []
  answer: string = ''

  constructor(initializer?: Partial<BookQuestionModel>) {
    if (initializer) {
      // Object.assign(this, initializer);
      this.id = initializer.id ?? this.id;
      this.question = initializer.question ?? this.question;
      this.question_audio = initializer.question_audio ?? this.question_audio;
      this.options = initializer.options ?? this.options;
      this.options_audio = initializer.options_audio ?? this.options_audio;
      this.answer = initializer.answer ?? this.answer;
    }
  }
}