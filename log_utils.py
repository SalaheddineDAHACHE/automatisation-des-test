import time

class logUtils:
    def generate_log_filenames(self, id_cas):
        timestamp = time.strftime("%Y%m%d%H%M%S")
        request_filename = f"requete_[{id_cas}].json_{timestamp}.log"
        reponse_filename = f"reponse_[{id_cas}].json_{timestamp}.log"
        return request_filename, reponse_filename
