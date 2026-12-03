#!/usr/bin/env python3
"""Génère le guide d'installation Mikadé pour l'iPhone (PDF, thème de l'app)."""
from fpdf import FPDF

DEEP_GREEN = (11, 46, 32)      # 0B2E20 fond
NAV_GREEN = (20, 61, 43)       # 143D2B cartes
CARD = (28, 74, 53)            # 1C4A35
YELLOW = (253, 230, 138)       # FDE68A accent
LIGHT = (209, 232, 219)        # D1E8DB texte clair
WHITE = (255, 255, 255)

FONT_DIR = "/tmp/flutter/bin/cache/dart-sdk/bin/resources/devtools/assets/fonts/Roboto/"


class GuidePDF(FPDF):
    def header(self):
        self.set_fill_color(*DEEP_GREEN)
        self.rect(0, 0, self.w, self.h, "F")

    def footer(self):
        self.set_y(-15)
        self.set_font("Roboto", "I", 8)
        self.set_text_color(*LIGHT)
        self.cell(0, 10, f"Mikadé — guide d'installation iPhone — page {self.page_no()}", align="C")


def title_page(pdf):
    pdf.set_auto_page_break(True, margin=20)
    pdf.add_page()
    pdf.ln(40)
    # cœur
    pdf.set_font("Roboto", "B", 20)
    pdf.set_text_color(*YELLOW)
    pdf.cell(0, 12, "Mikadé", align="C", new_x="LMARGIN", new_y="NEXT")
    pdf.set_font("Roboto", "", 40)
    pdf.set_text_color(*WHITE)
    pdf.cell(0, 25, "Mikadé", align="C", new_x="LMARGIN", new_y="NEXT")
    pdf.set_font("Roboto", "", 16)
    pdf.set_text_color(*YELLOW)
    pdf.cell(0, 12, "Votre monde à deux", align="C", new_x="LMARGIN", new_y="NEXT")
    pdf.ln(15)
    pdf.set_font("Roboto", "", 13)
    pdf.set_text_color(*LIGHT)
    pdf.multi_cell(0, 8, "Guide d'installation sur iPhone", align="C", new_x="LMARGIN", new_y="NEXT")
    pdf.ln(5)
    pdf.set_font("Roboto", "I", 11)
    pdf.set_x(pdf.l_margin)
    pdf.multi_cell(
        0, 7,
        "Durée totale : environ 3 minutes.\n"
        "Aucun compte à créer, aucune carte bancaire,\n"
        "aucune manipulation compliquée.",
        align="C", new_x="LMARGIN", new_y="NEXT",
    )
    pdf.ln(10)
    pdf.set_font("Roboto", "", 11)
    pdf.set_x(pdf.l_margin)
    pdf.multi_cell(
        0, 7,
        "Il te faut juste : ton iPhone, une connexion internet,\n"
        "et le code à 6 caractères que ton chéri t'a envoyé <3",
        align="C", new_x="LMARGIN", new_y="NEXT",
    )


def section(pdf, number, title):
    pdf.ln(4)
    pdf.set_fill_color(*NAV_GREEN)
    pdf.set_text_color(*YELLOW)
    pdf.set_font("Roboto", "B", 14)
    pdf.cell(0, 12, f"  Étape {number} — {title}", fill=True, new_x="LMARGIN", new_y="NEXT")
    pdf.ln(3)


def step(pdf, txt):
    pdf.set_x(pdf.l_margin)
    pdf.set_font("Roboto", "", 11)
    pdf.set_text_color(*WHITE)
    pdf.multi_cell(0, 7, f"  \u2022  {txt}", new_x="LMARGIN", new_y="NEXT")
    pdf.ln(0.5)


def note_box(pdf, title, lines, color=YELLOW):
    pdf.ln(2)
    pdf.set_fill_color(*CARD)
    pdf.set_x(pdf.l_margin)
    pdf.set_text_color(*color)
    pdf.set_font("Roboto", "B", 10)
    pdf.set_x(pdf.l_margin)
    pdf.multi_cell(0, 6, f"  {title}", fill=True, new_x="LMARGIN", new_y="NEXT")
    pdf.set_font("Roboto", "", 10)
    pdf.set_text_color(*LIGHT)
    for line in lines:
        pdf.set_x(pdf.l_margin)
        pdf.multi_cell(0, 6, f"  {line}", fill=True, new_x="LMARGIN", new_y="NEXT")
    pdf.ln(2)


def build():
    pdf = GuidePDF(format="A4")
    pdf.add_font("Roboto", "", FONT_DIR + "Roboto-Regular.ttf")
    pdf.add_font("Roboto", "B", FONT_DIR + "Roboto-Bold.ttf")
    pdf.add_font("Roboto", "I", FONT_DIR + "Roboto-Light.ttf")
    pdf.set_margins(18, 18, 18)
    title_page(pdf)

    # Étape 1
    pdf.add_page()
    section(pdf, 1, "Ouvrir le lien de l'application")
    step(pdf, "Prends ton iPhone et ouvre **Safari** (l'application avec l'icône boussole bleue).")
    step(pdf, "Dans la barre d'adresse en bas, tape exactement :")
    pdf.ln(1)
    pdf.set_fill_color(*CARD)
    pdf.set_text_color(*YELLOW)
    pdf.set_font("Roboto", "B", 12)
    pdf.cell(0, 10, "   mikaj7169.github.io/Mikad-app", fill=True, new_x="LMARGIN", new_y="NEXT")
    pdf.ln(2)
    step(pdf, "Appuie sur « Aller » (ou « Entrée ») sur le clavier.")
    pdf.ln(1)
    note_box(
        pdf,
        "Repère",
        [
            "Tu verras un écran vert foncé avec un cœur et « Mikadé — votre",
            "monde à deux » : c'est gagné, tu es au bon endroit !",
        ],
    )
    step(pdf, "Attends 2-3 secondes que l'application charge complètement.")

    # Étape 2
    pdf.add_page()
    section(pdf, 2, "Ajouter Mikadé sur ton écran d'accueil")
    step(pdf, "Une fois la page ouverte, appuie sur le bouton **Partager** en bas de Safari :")
    step(pdf, "c'est l'icône carrée avec une flèche qui sort vers le haut (en bas au centre).")
    pdf.ln(1)
    step(pdf, "Un menu glisse depuis le bas. Fais-le défiler avec ton doigt si nécessaire.")
    step(pdf, "Appuie sur « **Sur l'écran d'accueil** ».")
    pdf.ln(1)
    step(pdf, "Sur l'écran suivant, tu peux changer le nom si tu veux (laisse « Mikadé », c'est parfait).")
    step(pdf, "Appuie sur « **Ajouter** » en haut à droite.")
    pdf.ln(2)
    note_box(
        pdf,
        "C'est fait !",
        [
            "L'icône de Mikadé (un cœur vert foncé sur fond jaune clair) est",
            "maintenant sur ton écran d'accueil, comme une vraie application.",
            "Elle s'ouvrira en plein écran, sans barre de navigateur.",
        ],
    )

    # Étape 3
    pdf.add_page()
    section(pdf, 3, "Rejoindre ton couple avec le code")
    step(pdf, "Ouvre Mikadé depuis ta nouvelle icône sur l'écran d'accueil.")
    step(pdf, "Au premier démarrage, un petit tutoriel vert s'affiche : appuie sur « Suivant » puis « C'est parti ! ».")
    pdf.ln(1)
    step(pdf, "Sur l'écran d'accueil Mikadé, appuie sur « **Rejoindre avec un code** ».")
    step(pdf, "Tape le **code à 6 caractères** que ton chéri t'a envoyé")
    step(pdf, "(il le trouve dans son application : Réglages, puis « Votre code Mikadé »).")
    step(pdf, "Astuce : respecte bien les majuscules et ne mets pas d'espaces.")
    pdf.ln(1)
    step(pdf, "Appuie sur « **Rejoindre** ».")
    pdf.ln(2)
    note_box(
        pdf,
        "Tadaa !",
        [
            "Tu es connectée à votre espace à deux. Tout ce qu'il ajoute",
            "s'affiche instantanément chez toi, et inversement :",
            "l'agenda, la to-do, les petits mots, le thème de couleur…",
        ],
    )

    # Utilisation
    pdf.add_page()
    section(pdf, 4, "Comment ça marche au quotidien")
    pdf.set_font("Roboto", "B", 11)
    pdf.set_text_color(*YELLOW)
    pdf.multi_cell(0, 7, "  Les 5 onglets (en bas) :", new_x="LMARGIN", new_y="NEXT")
    items = [
        ("Accueil", "compte à rebours en direct jusqu'à votre prochain moment, et votre compteur de jours ensemble."),
        ("Agenda", "le calendrier du mois. Touche un jour pour voir la grille horaire. Les jours avec un moment sont marqués d'un point jaune."),
        ("To-do", "votre liste partagée avec catégories (séries, lieux à visiter…). Coche quand c'est fait — il voit qui a coché !"),
        ("Notifs", "envoie-lui des petits mots en un tap. Glisse un mot vers la gauche pour le supprimer, vers la droite pour le modifier."),
        ("Réglages", "votre code de couple, la date anniversaire, le thème de couleur, et le bouton pour revoir le tutoriel."),
    ]
    for name, desc in items:
        pdf.set_font("Roboto", "B", 11)
        pdf.set_text_color(*WHITE)
        pdf.multi_cell(0, 6.5, f"  \u2022  {name} — {desc}", new_x="LMARGIN", new_y="NEXT")
        pdf.ln(1)
    pdf.ln(2)
    note_box(
        pdf,
        "Petites astuces",
        [
            "\u2022  Change d'onglet en glissant le doigt vers la gauche ou la droite.",
            "\u2022  Glisse une tâche vers la gauche pour la supprimer.",
            "\u2022  Reste appuyé sur un raccourci de message pour le modifier.",
            "\u2022  Ferme et rouvre l'appli pour recevoir les derniers messages",
            "   si elle est restée en arrière-plan (l'iPhone limite les notifs).",
            "\u2022  Le tutoriel est rejouable : Réglages, puis « Revoir le tutoriel ».",
        ],
    )

    # Problèmes
    pdf.add_page()
    section(pdf, 5, "En cas de problème")
    pdf.set_font("Roboto", "B", 11)
    pdf.set_text_color(*YELLOW)
    pdf.multi_cell(0, 7, "  Problèmes fréquents et solutions :", new_x="LMARGIN", new_y="NEXT")
    probs = [
        ("« Configuration Firebase requise »",
         "Pas de panique : ferme complètement l'appli et rouvre-la. Si ça persiste, envoie une capture d'écran du message d'erreur exact."),
        ("« Code introuvable »",
         "Vérifie que tu as bien recopié les 6 caractères (sans espace). Demande-lui de relire son code dans Réglages."),
        ("L'application ne s'ouvre pas depuis l'écran d'accueil",
         "Vérifie ta connexion internet (Wi-Fi ou 4G), puis rouvre-la. Tu peux aussi retourner sur le lien Safari."),
        ("Un message d'erreur s'affiche",
         "Prends une capture d'écran et envoie-la à ton chéri : le message complet permet de corriger le problème rapidement."),
    ]
    for title, sol in probs:
        pdf.set_x(pdf.l_margin)
        pdf.set_font("Roboto", "B", 10.5)
        pdf.set_text_color(*WHITE)
        pdf.multi_cell(0, 6, f"  \u2022  {title}", new_x="LMARGIN", new_y="NEXT")
        pdf.set_font("Roboto", "", 10)
        pdf.set_text_color(*LIGHT)
        pdf.multi_cell(0, 6, f"      {sol}", new_x="LMARGIN", new_y="NEXT")
        pdf.ln(1.5)

    pdf.ln(3)
    pdf.set_font("Roboto", "B", 14)
    pdf.set_text_color(*YELLOW)
    pdf.cell(0, 10, "Bon premier lancement à deux !", align="C", new_x="LMARGIN", new_y="NEXT")
    pdf.set_font("Roboto", "", 10)
    pdf.set_text_color(*LIGHT)
    pdf.cell(0, 7, "Mikadé, fait avec <3 pour vous deux", align="C")

    out = "Guide_Mikade_iPhone.pdf"
    pdf.output(out)
    print("PDF généré :", out)


if __name__ == "__main__":
    build()
