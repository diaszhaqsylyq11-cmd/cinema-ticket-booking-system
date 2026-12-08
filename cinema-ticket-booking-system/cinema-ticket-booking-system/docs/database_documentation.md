# Дерекқор құжаттамасы

![ERD](erd.png)

## Кестелер
| Кесте | Мақсаты | Жол саны |
|---|---|---|
| genres | Жанрлар | 6 |
| movies | Фильмдер | 12 |
| halls | Залдар | 3 |
| seats | Залдағы орындар | 124 |
| showtimes | Сеанстар | 85 |
| customers | Клиенттер | 60 |
| bookings | Броньдар | 195 |
| tickets | Билеттер (сеанстағы орын) | 347 |
| payments | Төлемдер | 183 |

### genres
| Баған | Түрі |
|---|---|
| genre_id | int |
| name | varchar |

### movies
| Баған | Түрі |
|---|---|
| movie_id | int |
| title | varchar |
| genre_id | int |
| duration_min | int |
| age_rating | varchar |
| release_date | date |
| description | varchar |

### halls
| Баған | Түрі |
|---|---|
| hall_id | int |
| name | varchar |
| total_rows | int |
| seats_per_row | int |

### seats
| Баған | Түрі |
|---|---|
| seat_id | int |
| hall_id | int |
| row_num | int |
| seat_num | int |
| seat_type | varchar |

### showtimes
| Баған | Түрі |
|---|---|
| showtime_id | int |
| movie_id | int |
| hall_id | int |
| start_time | timestamp |
| price | numeric |

### customers
| Баған | Түрі |
|---|---|
| customer_id | int |
| full_name | varchar |
| email | varchar |
| phone | varchar |
| created_at | timestamp |

### bookings
| Баған | Түрі |
|---|---|
| booking_id | int |
| customer_id | int |
| showtime_id | int |
| booking_date | timestamp |
| status | varchar |

### tickets
| Баған | Түрі |
|---|---|
| ticket_id | int |
| booking_id | int |
| showtime_id | int |
| seat_id | int |
| price | numeric |
| status | varchar |

### payments
| Баған | Түрі |
|---|---|
| payment_id | int |
| booking_id | int |
| amount | numeric |
| method | varchar |
| payment_date | timestamp |
| status | varchar |

## Деректер тұтастығының ережелері
- Билет пен оның броні бір сеансқа жатады (құрама сыртқы кілт).
- Бір сеанста бір орын екі рет сатылмайды (белсенді билеттерге арналған ішінара бірегей индекс).
- Бір залда бір уақытта басталатын екі сеанс болмайды.
- Бронь мәртебесі Cancelled болғанда триггер оның билеттерін де Cancelled етеді.
- CHECK мәртебелерді, төлем тәсілдерін, орын түрлерін, бағаларды шектейді.

## Модельдің шектеулері
Сеанстардың ұзақтығы бойынша қиылысуы және орынның сеанс залына тиесілігі тексерілмейді.
