"""Репозиторий түбінен: python docs/build_pdfs.py."""
from pathlib import Path
from reportlab.pdfgen import canvas
from reportlab.lib.pagesizes import A4, landscape
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.utils import simpleSplit, ImageReader

ROOT = Path(__file__).resolve().parent.parent
pdfmetrics.registerFont(TTFont('DejaVu', 'C:/Windows/Fonts/DejaVuSans.ttf'))
pdfmetrics.registerFont(TTFont('DejaVu-Bold', 'C:/Windows/Fonts/DejaVuSans-Bold.ttf'))
NAVY = '#12345a'
BLUE = '#1b79a8'
PALE = '#eaf3fa'
INK = '#18324f'

def text(c, x, y, content, size=11, width=480, leading=None, bold=False, color=INK):
    c.setFillColor(color)
    c.setFont('DejaVu-Bold' if bold else 'DejaVu', size)
    leading = leading or size * 1.55
    for line in simpleSplit(content, 'DejaVu-Bold' if bold else 'DejaVu', size, width):
        c.drawString(x, y, line)
        y -= leading
    return y

def page(c, title, number, w=A4[0], h=A4[1]):
    c.setFillColor(NAVY); c.rect(0, h-118, w, 118, fill=1, stroke=0)
    text(c, 45, h-53, title, 24, w-90, 31, True, '#ffffff')
    text(c, 45, h-87, 'TECHMARKET · POSTGRESQL · ҚАЗАҚСТАН', 10, w-90, 14, False, '#b9def2')
    c.setStrokeColorRGB(.82,.88,.93); c.line(45, 41, w-45, 41)
    text(c, 45, 25, f'CASE 25 · {number}', 9, 220, color='#65788d')

def section(c, y, heading, body):
    y=text(c,45,y,heading,15,500,24,True,NAVY)-3
    y=text(c,45,y,body,10.5,505,17)
    return y-24

report=canvas.Canvas(str(ROOT/'docs/final_report.pdf'), pagesize=A4, pageCompression=1)
w,h=A4
page(report,'TechMarket E-Commerce Analytics', '1 / 4')
y=h-150
y=text(report,45,y,'Қорытынды техникалық есеп',19,500,29,True,NAVY)-18
y=section(report,y,'Жобаның мақсаты','Қазақстандағы 10 қала мен 20 филиалдың сатылымын, сатып алуын, қойма қорын, қайтарымын және операциялық шығынын бір PostgreSQL моделінде талдау.')
y=section(report,y,'Модель','25 кесте 3NF қағидасымен байланыстырылған. Сату жолы тарихи бірлік өзіндік құнын сақтайды. Қайтарым ақшасы түсімді азайтады; қайта сатуға жарайтын тауар құны ғана кері жазылады.')
y=section(report,y,'Оқу деректерінің көлемі','80 тауар, 20 қойма, 1 600 қойма–тауар қалдығы, 400 тапсырыс, 800 сату жолы, 240 қайтарым және 250 операциялық шығын. Барлық ақша сомасы KZT.')
y=section(report,y,'Орындалған материалдар','Үш дерекқор скрипті, алты SQL топтамасы, сұраныстардың нақты мәтіндік нәтижелері, ERD және қорытынды талдау жасалды.')
report.showPage()
page(report,'Дерекқор және есептеу әдісі','2 / 4')
y=h-150
for head,body in [
 ('Байланыстар','Қалалар филиалдармен, филиалдар қоймалармен және қызметкерлермен байланысады. Тапсырыс клиентке, филиалға және сатушыға сілтейді. Сату мен сатып алу жолдары өнімдерді транзакциялармен M:M арқылы байланыстырады.'),
 ('Тарихи құн','order_items.unit_cost_at_sale_kzt сату сәтіндегі құнды бекітеді. Кейінгі products.current_cost_kzt өзгерісі бұрынғы нәтижені қайта есептемейді.'),
 ('P&L формуласы','Сатылым − қайтарылған ақша − сатылған тауар құны + жарамды қайтарым құны − операциялық шығын. Әр компонент филиал бойынша жеке агрегатталып, содан кейін біріктіріледі.'),
 ('Сұраныстар','Алты файл SELECT, WHERE, BETWEEN, IN, LIKE, агрегаттау, HAVING, JOIN, CASE және қауіпсіз ROLLBACK үлгілерін қамтиды. Қосымша талдау сатып алу, қор индикаторы, филиал және сатушы тиімділігін көрсетеді.'),
 ('Тексеру','PostgreSQL 18-де үш дерекқор файлы мен алты сұраныс файлы ON_ERROR_STOP=1 режимінде қатесіз орындалды. Нақты шығыстар results/query_results ішінде сақталды.')
]: y=section(report,y,head,body)
report.showPage()
page(report,'Қаржылық нәтиже','3 / 4')
y=h-155
rows=[('Төленген сатылым','5 366 112'),('Қайтарылған ақша','−1 341 564'),('Сатылған тауардың тарихи құны','−2 985 600'),('Жарамды қайтарым құны','+497 600'),('Операциялық шығын','−4 862 500'),('Таза нәтиже','−3 325 952')]
for i,(label,value) in enumerate(rows):
    report.setFillColor(PALE if i%2==0 else '#ffffff'); report.rect(45,y-13,w-90,43,fill=1,stroke=0)
    text(report,56,y+3,label,11,350,bold=i==5)
    text(report,405,y+3,value+' KZT',11,155,bold=i==5)
    y-=43
y-=28
y=section(report,y,'Таза маржа','−82,64%. Бұл синтетикалық оқу дерегінде операциялық шығындар түсімнен жоғары.')
y=section(report,y,'Қайтарым','320 аяқталған әрі төленген тапсырыстың 240-ында қайтарым бар: 75%. 160 бірлік қайта сатуға жарайды, 80 бірлік жарамсыз.')
y=section(report,y,'География','Қызылордадағы орташа чек 27 300 KZT; Алматыда 6 875 KZT. Қостанайдың екінші филиалындағы зиян ең аз: −101 340 KZT.')
report.showPage()
page(report,'Қорытынды және ұсыныстар','4 / 4')
y=h-155
for head,body in [
 ('Қайтарым сапасы','Қайтарым себептерін филиал және өнім бойынша бақылап, жарамсыз тауар үлесін азайтуға бағытталған әрекеттерді тексеру.'),
 ('Шығын тәртібі','Жалдау, коммуналдық, жарнама және тасымал шығындарын сатылыммен ай сайын салыстыру.'),
 ('Қойма айналымы','Ағымдағы сатылым/қалдық қатынасы тек оқу индикаторы. Нақты айналым үшін мерзім басы мен соңындағы орташа қор керек.'),
 ('Өндірістік қорғау','Төлем сомасының сату жолдарына теңдігін, қайтарылған санның сатылған саннан аспауын және жеткізу мекенжайының клиентке тиесілігін қосымша транзакциялық логикамен қорғау.'),
 ('Дереккөз','database/ ішіндегі орындалатын SQL және results/query_results/06_business_analysis.txt. Бұл нәтиже нақты компанияның болжамы емес.')
]: y=section(report,y,head,body)
report.save()

sw,sh=landscape(A4)
slides=canvas.Canvas(str(ROOT/'presentation/final_presentation.pdf'), pagesize=(960,540), pageCompression=1)
deck=[
 ('TechMarket E-Commerce Analytics','Қазақстандағы филиалдар мен қоймалар аналитикасы','PostgreSQL 18 · CASE 25'),
 ('Мәселе және мақсат','Сатылым, сатып алу, қор және қайтарым деректерін бір есепке біріктіру.','Мақсат: филиалдың нақты P&L нәтижесін шығару.'),
 ('25 кестелі архитектура','10 қала · 20 филиал · 20 қойма · 80 өнім','Сатып алу → қойма → тапсырыс → төлем → қайтарым'),
 ('SQL және P&L','SELECT, сүзу, агрегаттау, JOIN, CASE және 6 бизнес талдау топтамасы.','Тарихи құн сату жолында; компоненттер филиал бойынша бөлек жиналады.'),
 ('Негізгі көрсеткіштер','Сатылым 5 366 112 KZT · қайтарым 1 341 564 KZT','Пайда −3 325 952 KZT · таза маржа −82,64%.'),
 ('Қорытынды','240 қайтарым: 160 жарамды, 80 жарамсыз.','Қайтарым себептерін бақылау және шығын құрылымын оңтайландыру.')
]
for i,(heading,body,callout) in enumerate(deck):
    slides.setFillColor(NAVY if i==0 else '#f7fafc');slides.rect(0,0,960,540,fill=1,stroke=0)
    text(slides,60,482,f'{i+1:02d} / 06  ·  TECHMARKET',11,800,color='#8ed7ff' if i==0 else BLUE)
    text(slides,60,420,heading,31,840,42,True,'#ffffff' if i==0 else NAVY)
    slides.setFillColor('#8ed7ff' if i==0 else BLUE);slides.roundRect(60,364,780,6,3,fill=1,stroke=0)
    if i==2:
        slides.drawImage(ImageReader(str(ROOT/'docs/erd.png')),495,84,width=405,height=300,preserveAspectRatio=True,anchor='c',mask='auto')
        text(slides,60,300,body,19,390,30,color='#ffffff' if i==0 else INK)
        text(slides,60,170,callout,15,390,25,True,'#ffffff' if i==0 else BLUE)
    else:
        text(slides,60,304,body,22,800,34,color='#ffffff' if i==0 else INK)
        slides.setFillColor('#19446f' if i==0 else PALE);slides.roundRect(60,110,840,98,12,fill=1,stroke=0)
        text(slides,82,169,callout,18,795,27,True,'#ffffff' if i==0 else NAVY)
    text(slides,60,45,'PostgreSQL · KZT · синтетикалық оқу деректері',10,800,color='#b9def2' if i==0 else '#7b8ea3')
    slides.showPage()
slides.save()
print('PDF файлдары жасалды')
