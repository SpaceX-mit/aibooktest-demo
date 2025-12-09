

export interface BookMarketListItem {
  bookId: string,
  country: string,
  lang: string,
  title: string,
  description: string,
  cover: string,
  type: string,
  ageRange: string,
  recommendedAt: number,
  downloads: number,
  fromUserId: string,
  status: string,
  themes: string[],
  createdAt: number,
  updatedAt: number,
  isExactMatch: boolean
}

export interface BookMarketListResponse {
  books: BookMarketListItem[]
  total: number
}


export interface ThemeItem{
  themeId: number,
  name: string,
  description: string,
  cover: string,
  recommendScore: number,
  bookCount: number
}

export interface ThemeListResponse {
  themes: ThemeItem[]
}

