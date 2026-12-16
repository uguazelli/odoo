from odoo import fields, models

class ResPartner(models.Model):
    _inherit = "res.partner"

    learning_note = fields.Char(string="Learning note")
